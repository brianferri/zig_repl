const std = @import("std");
const compiler_build = @import("build.compiler.zig");

pub fn build(b: *std.Build) void { // $ls root_id 1
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const wasm_target = b.resolveTargetQuery(.{ .cpu_arch = .wasm32, .os_tag = .wasi });
    const wasm_optimize: std.builtin.OptimizeMode = .ReleaseSmall;

    const zig_dep = b.dependency("zig", .{});
    const zig_lib = zig_dep.path("lib");

    const repl_options = b.addOptions();
    const repl_options_module = repl_options.createModule();
    repl_options.addOptionPathDirectory("zig_lib", zig_lib);
    repl_options.addOptionPathUntracked("cache_dir", std.Build.LazyPath.cache_root.path(b, "repl-session"));

    const compiler = compiler_build.module(b, target, optimize);
    const modules = createModules(b, target, optimize, compiler, repl_options_module, zig_lib);

    const exe_module = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "repl", .module = modules.repl },
            .{ .name = "drivers", .module = modules.drivers },
        },
    });
    exe_module.addImport("build_options", repl_options_module);
    // ? A Windows libc imports kernel32, which the REPL avoids; std reaches Windows through ntdll.
    exe_module.link_libc = target.result.os.tag != .windows;

    const exe = b.addExecutable(.{
        .name = "zig_repl",
        .root_module = exe_module,
        .zig_lib_dir = zig_lib,
    });
    b.installArtifact(exe);

    const compiler_wasm = compiler_build.module(b, wasm_target, wasm_optimize);
    const modules_wasm = createModules(
        b,
        wasm_target,
        wasm_optimize,
        compiler_wasm,
        repl_options_module,
        zig_lib,
    );

    const wasm_module = b.createModule(.{
        .root_source_file = b.path("src/root_wasm.zig"),
        .target = wasm_target,
        .optimize = wasm_optimize,
        .single_threaded = true,
        .imports = &.{
            .{ .name = "repl", .module = modules_wasm.repl },
            .{ .name = "drivers", .module = modules_wasm.drivers },
        },
    });

    const wasm = b.addExecutable(.{
        .name = "zig_repl",
        .root_module = wasm_module,
        .zig_lib_dir = zig_lib,
    });
    wasm.rdynamic = true;
    wasm.entry = .disabled;
    // * see the vendored `build.zig` `stack_size`
    wasm.stack_size = 46 * 1024 * 1024;

    const pack_tool = b.addExecutable(.{
        .name = "tar_gz",
        .root_module = b.createModule(.{
            .root_source_file = b.path("tools/tar_gz.zig"),
            .target = b.resolveTargetQuery(.{}),
            .optimize = .ReleaseFast,
        }),
    });

    const run_step = b.step("run", "Run the REPL");
    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();
    run_step.dependOn(&run_cmd.step);

    const docs_step = b.step("docs", "Generate library documentation");
    docs_step.dependOn(&b.addInstallDirectory(.{
        .install_dir = .prefix,
        .install_subdir = "docs",
        .source_dir = b.addObject(.{
            .name = "zig_repl",
            .root_module = modules.repl,
            .zig_lib_dir = zig_lib,
        }).getEmittedDocs(),
    }).step);

    const pack_std = b.addRunArtifact(pack_tool);
    pack_std.addDirectoryArg(zig_lib);
    const std_targz = pack_std.addOutputFileArg("lib.tar.gz");
    _ = pack_std.addDepFileOutputArg2("lib.d", .{});

    const wasm_step = b.step("wasm", "Build the wasm (WASI) REPL + web frontend");
    const web_dir: std.Build.InstallDir = .{ .custom = "web" };
    wasm_step.dependOn(&b.addInstallArtifact(wasm, .{ .dest_dir = .{ .override = web_dir } }).step);
    wasm_step.dependOn(&b.addInstallFileWithDir(std_targz, web_dir, "lib.tar.gz").step);
    wasm_step.dependOn(&b.addInstallDirectory(.{
        .source_dir = b.path("web/public"),
        .install_dir = .prefix,
        .install_subdir = "web",
    }).step);

    const test_filters = b.option([]const []const u8, "test-filter", "Skip tests that do not match any filter") orelse &.{};
    const test_step = b.step("test", "Run unit tests");
    const test_modules = [_]*std.Build.Module{
        modules.repl,
        modules.explorer,
        modules.drivers,
        exe_module,
        modules.device,
        modules.terminal,
        modules.editor,
    };
    for (test_modules) |test_module| {
        const tests = b.addTest(.{
            .root_module = test_module,
            .zig_lib_dir = zig_lib,
            .filters = test_filters,
        });
        test_step.dependOn(&b.addRunArtifact(tests).step);
    }
}

/// The REPL's modules and the explorer, device, terminal and editor modules its drivers compose,
/// built for `target` against `compiler`. A wasm target builds them single threaded, as it builds
/// the compiler (see `build.compiler.module`). `options` is the REPL's `build_options`, which the
/// tests that stand up a session read the vendored standard library's path from. `zig_lib` is the
/// vendored compiler's lib directory, whose musl tables the editor measures characters with (see
/// `editor/codepoint_width.zig`).
fn createModules(
    b: *std.Build,
    target: std.Build.ResolvedTarget,
    optimize: std.builtin.OptimizeMode,
    compiler: *std.Build.Module,
    options: *std.Build.Module,
    zig_lib: std.Build.LazyPath,
) struct {
    repl: *std.Build.Module,
    explorer: *std.Build.Module,
    device: *std.Build.Module,
    terminal: *std.Build.Module,
    editor: *std.Build.Module,
    drivers: *std.Build.Module,
} {
    const single_threaded = target.result.cpu.arch.isWasm();

    const repl = b.createModule(.{
        .root_source_file = b.path("src/repl.zig"),
        .target = target,
        .optimize = optimize,
        .single_threaded = single_threaded,
        .imports = &.{
            .{ .name = "compiler", .module = compiler },
            .{ .name = "build_options", .module = options },
        },
    });
    const device = b.createModule(.{
        .root_source_file = b.path("src/device.zig"),
        .target = target,
        .optimize = optimize,
        .single_threaded = single_threaded,
    });
    const terminal = b.createModule(.{
        .root_source_file = b.path("src/terminal.zig"),
        .target = target,
        .optimize = optimize,
        .single_threaded = single_threaded,
        .imports = &.{
            .{ .name = "device", .module = device },
        },
    });
    const editor = b.createModule(.{
        .root_source_file = b.path("src/editor.zig"),
        .target = target,
        .optimize = optimize,
        .single_threaded = single_threaded,
        .imports = &.{
            .{ .name = "device", .module = device },
        },
    });
    for ([_][]const u8{ "nonspacing.h", "wide.h" }) |table| {
        editor.addAnonymousImport(table, .{
            .root_source_file = zig_lib.path(b, b.fmt("libc/musl/src/ctype/{s}", .{table})),
        });
    }
    const explorer = b.createModule(.{
        .root_source_file = b.path("src/explorer.zig"),
        .target = target,
        .optimize = optimize,
        .single_threaded = single_threaded,
        .imports = &.{
            .{ .name = "compiler", .module = compiler },
            .{ .name = "repl", .module = repl },
            .{ .name = "build_options", .module = options },
        },
    });
    const drivers = b.createModule(.{
        .root_source_file = b.path("src/drivers.zig"),
        .target = target,
        .optimize = optimize,
        .single_threaded = single_threaded,
        .imports = &.{
            .{ .name = "compiler", .module = compiler },
            .{ .name = "repl", .module = repl },
            .{ .name = "explorer", .module = explorer },
            .{ .name = "terminal", .module = terminal },
            .{ .name = "editor", .module = editor },
            .{ .name = "device", .module = device },
            .{ .name = "build_options", .module = options },
        },
    });

    return .{
        .repl = repl,
        .explorer = explorer,
        .device = device,
        .terminal = terminal,
        .editor = editor,
        .drivers = drivers,
    };
}
