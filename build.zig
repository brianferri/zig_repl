const std = @import("std");
const compiler_build = @import("build.compiler.zig");

pub fn build(b: *std.Build) void { // $ls root_id 1
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const wasm_target = b.resolveTargetQuery(.{ .cpu_arch = .wasm32, .os_tag = .wasi });
    const wasm_optimize: std.builtin.OptimizeMode = .ReleaseSmall;

    const zig_dep = b.dependency("zig", .{});

    const repl_options = b.addOptions();
    const repl_options_module = repl_options.createModule();
    repl_options.addOptionPathDirectory("zig_lib", zig_dep.path("lib"));
    repl_options.addOptionPathUntracked("cache_dir", std.Build.LazyPath.cache_root.path(b, "repl-session"));

    const compiler = compiler_build.module(b, target, optimize);

    const repl = b.createModule(.{
        .root_source_file = b.path("src/repl.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "compiler", .module = compiler },
        },
    });

    const device = b.createModule(.{
        .root_source_file = b.path("src/device.zig"),
        .target = target,
        .optimize = optimize,
    });

    const terminal = b.createModule(.{
        .root_source_file = b.path("src/terminal.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "device", .module = device },
        },
    });

    const editor = b.createModule(.{
        .root_source_file = b.path("src/editor.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "device", .module = device },
        },
    });

    const drivers = b.createModule(.{
        .root_source_file = b.path("src/drivers.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "repl", .module = repl },
            .{ .name = "terminal", .module = terminal },
            .{ .name = "editor", .module = editor },
            .{ .name = "device", .module = device },
        },
    });
    // * `:dump`'s test stands up a session against the vendored standard library.
    drivers.addImport("build_options", repl_options_module);

    const exe_module = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "repl", .module = repl },
            .{ .name = "drivers", .module = drivers },
        },
    });
    if (target.result.os.tag == .windows) exe_module.linkSystemLibrary("kernel32", .{});
    exe_module.addImport("build_options", repl_options_module);
    exe_module.link_libc = true;

    const exe = b.addExecutable(.{
        .name = "zig_repl",
        .root_module = exe_module,
        .zig_lib_dir = zig_dep.path("lib"),
    });
    b.installArtifact(exe);

    const repl_wasm = b.createModule(.{
        .root_source_file = b.path("src/repl.zig"),
        .target = wasm_target,
        .optimize = wasm_optimize,
        .single_threaded = true,
        .imports = &.{
            .{ .name = "compiler", .module = compiler_build.module(b, wasm_target, wasm_optimize) },
        },
    });
    const device_wasm = b.createModule(.{
        .root_source_file = b.path("src/device.zig"),
        .target = wasm_target,
        .optimize = wasm_optimize,
        .single_threaded = true,
    });
    const terminal_wasm = b.createModule(.{
        .root_source_file = b.path("src/terminal.zig"),
        .target = wasm_target,
        .optimize = wasm_optimize,
        .single_threaded = true,
        .imports = &.{
            .{ .name = "device", .module = device_wasm },
        },
    });
    const editor_wasm = b.createModule(.{
        .root_source_file = b.path("src/editor.zig"),
        .target = wasm_target,
        .optimize = wasm_optimize,
        .single_threaded = true,
        .imports = &.{
            .{ .name = "device", .module = device_wasm },
        },
    });
    const drivers_wasm = b.createModule(.{
        .root_source_file = b.path("src/drivers.zig"),
        .target = wasm_target,
        .optimize = wasm_optimize,
        .single_threaded = true,
        .imports = &.{
            .{ .name = "repl", .module = repl_wasm },
            .{ .name = "terminal", .module = terminal_wasm },
            .{ .name = "editor", .module = editor_wasm },
            .{ .name = "device", .module = device_wasm },
        },
    });

    const wasm_module = b.createModule(.{
        .root_source_file = b.path("src/wasm.zig"),
        .target = wasm_target,
        .optimize = wasm_optimize,
        .single_threaded = true,
        .imports = &.{
            .{ .name = "repl", .module = repl_wasm },
            .{ .name = "drivers", .module = drivers_wasm },
        },
    });

    const wasm = b.addExecutable(.{
        .name = "zig_repl",
        .root_module = wasm_module,
        .zig_lib_dir = zig_dep.path("lib"),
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
            .root_module = repl,
            .zig_lib_dir = zig_dep.path("lib"),
        }).getEmittedDocs(),
    }).step);

    const pack_std = b.addRunArtifact(pack_tool);
    pack_std.addDirectoryArg(zig_dep.path("lib"));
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

    const repl_test_module = b.createModule(.{
        .root_source_file = b.path("src/repl.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{.{ .name = "compiler", .module = compiler }},
    });
    repl_test_module.addOptions("build_options", repl_options);

    const test_filters = b.option([]const []const u8, "test-filter", "Skip tests that do not match any filter") orelse &.{};
    const repl_tests = b.addTest(.{
        .root_module = repl_test_module,
        .zig_lib_dir = zig_dep.path("lib"),
        .filters = test_filters,
    });
    const drivers_tests = b.addTest(.{
        .root_module = drivers,
        .zig_lib_dir = zig_dep.path("lib"),
    });
    const exe_tests = b.addTest(.{
        .root_module = exe_module,
        .zig_lib_dir = zig_dep.path("lib"),
    });
    const device_tests = b.addTest(.{
        .root_module = device,
    });
    const terminal_tests = b.addTest(.{
        .root_module = terminal,
    });
    const editor_tests = b.addTest(.{
        .root_module = editor,
    });

    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&b.addRunArtifact(repl_tests).step);
    test_step.dependOn(&b.addRunArtifact(drivers_tests).step);
    test_step.dependOn(&b.addRunArtifact(exe_tests).step);
    test_step.dependOn(&b.addRunArtifact(device_tests).step);
    test_step.dependOn(&b.addRunArtifact(terminal_tests).step);
    test_step.dependOn(&b.addRunArtifact(editor_tests).step);
}
