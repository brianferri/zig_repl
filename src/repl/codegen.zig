//! Compiles a standalone program through the real compiler's self-hosted backend: a wasm target the
//! browser instantiates and runs, or a native target whose lowering the explorer records while it
//! compiles (see `lowering`).
//!
//! Each compile is one `Compilation`: the root source file is analyzed and lowered by the backend,
//! and the binary emitted to `out_path`, where a program to run is read back from. The target is
//! chosen per call; the build carries every self-hosted backend (see `build.compiler.zig`).

const std = @import("std");
const compiler = @import("compiler");

const Compilation = compiler.Compilation;
const Module = compiler.Module;
const Environment = @import("env.zig").Environment;

const assert = std.debug.assert;

const source_dir = "codegen_src";
const source_path = source_dir ++ "/prog.zig";

/// Compiles `source` for `target_query` and emits the binary to `out_path`. The analysis errors, if
/// any, are rendered to `diag`; on success the caller reads `out_path` from the filesystem.
pub fn compile(
    gpa: std.mem.Allocator,
    env: *Environment,
    zig_lib: []const u8,
    cache_dir: []const u8,
    target_query: std.Target.Query,
    output_mode: std.builtin.OutputMode,
    source: []const u8,
    out_path: []const u8,
    diag: *std.Io.Writer,
) !void {
    assert(source.len > 0);

    const io = env.io();
    {
        var arena_instance: std.heap.ArenaAllocator = .init(gpa);
        defer arena_instance.deinit();
        const arena = arena_instance.allocator();

        const environ_map = try arena.create(std.process.Environ.Map);
        environ_map.* = try (std.process.Environ.empty).createMap(arena);
        const cwd_path = try std.zig.getResolvedCwd(io, arena);
        var dirs = try env.directories(arena, zig_lib, cache_dir, environ_map, cwd_path);
        defer env.closeDirectories(&dirs);

        try dirs.global_cache.handle.createDirPath(io, source_dir);
        var file = try dirs.global_cache.handle.createFile(io, source_path, .{ .truncate = true });
        defer file.close(io);
        var buffer: [256]u8 = undefined;
        var writer = file.writer(io, &buffer);
        try writer.interface.writeAll(source);
        try writer.interface.flush();
    }

    try compileFile(
        gpa,
        env,
        zig_lib,
        cache_dir,
        target_query,
        output_mode,
        source_dir,
        std.fs.path.basename(source_path),
        out_path,
        diag,
    );
}

/// Compiles the program whose root source file is `root_src_path`, relative to `root_dir`, a
/// directory relative to the global cache directory, for `target_query`, and emits the binary to
/// `out_path`. The root file's `@import`s of other files resolve inside `root_dir`. The analysis
/// errors, if any, are rendered to `diag`; on success the caller reads `out_path` from the
/// filesystem.
pub fn compileFile(
    gpa: std.mem.Allocator,
    env: *Environment,
    zig_lib: []const u8,
    cache_dir: []const u8,
    target_query: std.Target.Query,
    output_mode: std.builtin.OutputMode,
    root_dir: []const u8,
    root_src_path: []const u8,
    out_path: []const u8,
    diag: *std.Io.Writer,
) !void {
    assert(root_dir.len > 0);
    assert(root_src_path.len > 0);
    assert(out_path.len > 0);

    const io = env.io();
    var arena_instance: std.heap.ArenaAllocator = .init(gpa);
    defer arena_instance.deinit();
    const arena = arena_instance.allocator();

    const environ_map = try arena.create(std.process.Environ.Map);
    environ_map.* = try (std.process.Environ.empty).createMap(arena);
    const cwd_path = try std.zig.getResolvedCwd(io, arena);

    var dirs = try env.directories(arena, zig_lib, cache_dir, environ_map, cwd_path);
    defer env.closeDirectories(&dirs);

    const thread_limit: usize = @max(std.Thread.getCpuCount() catch 1, 1);
    try env.prepareThreads(thread_limit);

    const resolved_target: Module.ResolvedTarget = .{
        .result = std.zig.resolveTargetQueryOrFatal(io, arena, target_query),
        .is_native_os = false,
        .is_native_abi = false,
        .is_explicit_dynamic_linker = false,
    };

    const config = try Compilation.Config.resolve(.{
        .output_mode = output_mode,
        .resolved_target = resolved_target,
        .is_test = false,
        .have_zcu = true,
        .emit_bin = true,
        .root_optimize_mode = .ReleaseSmall,
        .use_llvm = false,
        .use_lld = false,
        .use_clang = false,
    });

    const root_mod = try Module.create(arena, .{
        .paths = .{
            .root = .{ .root = .global_cache, .sub_path = try arena.dupe(u8, root_dir) },
            .root_src_path = try arena.dupe(u8, root_src_path),
        },
        .fully_qualified_name = "root",
        .cc_argv = &.{},
        .inherited = .{
            .resolved_target = resolved_target,
            .optimize_mode = .ReleaseSmall,
            .strip = false,
        },
        .global = config,
        .parent = null,
    });

    var create_diag: Compilation.CreateDiagnostic = undefined;
    const comp = Compilation.create(gpa, arena, io, &create_diag, .{
        .dirs = dirs,
        .root_name = "prog",
        .config = config,
        .root_mod = root_mod,
        .main_mod = root_mod,
        .emit_bin = .{ .yes_path = out_path },
        .thread_limit = thread_limit,
        .cache_mode = .none,
        .environ_map = environ_map,
    }) catch |err| {
        try diag.print("failed to create the compilation: {t} ({f})\n", .{ err, create_diag });
        return error.CompileFailed;
    };
    defer comp.destroy();

    try comp.update(.none);

    var bundle = try comp.getAllErrorsAlloc();
    defer bundle.deinit(gpa);
    if (bundle.errorMessageCount() != 0) {
        try bundle.renderToWriter(.{}, diag);
        return error.CompileFailed;
    }
}
