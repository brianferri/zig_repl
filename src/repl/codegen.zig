//! Compiles a standalone program through the real compiler's self-hosted backend: a wasm target the
//! browser instantiates and runs, or a native target whose lowering a caller reads while it
//! compiles (see `Hooks`).
//!
//! Each compile is one `Compilation`: the root source file is analyzed and lowered by the backend,
//! and the binary emitted to `out_path`, where a program to run is read back from. The target is
//! chosen per call; the build carries every self-hosted backend (see `build.compiler.zig`).

const std = @import("std");
const compiler = @import("compiler");

const Compilation = compiler.Compilation;
const Module = compiler.Module;
const PerThread = compiler.Zcu.PerThread;
const CodeGen = compiler.backends.x86_64.CodeGen;
const Environment = @import("env.zig").Environment;

const assert = std.debug.assert;

const source_dir = "codegen_src";
const source_path = source_dir ++ "/prog.zig";

/// What a caller reads from a compile as the compiler produces it: the compiler's own hooks,
/// installed for that compile alone (see `compile`). A null hook reads nothing. Several functions
/// generate at once on different threads (see `Zcu.CodegenTaskPool`), so `generated`, `mir_origin`
/// and `x86_64_added_inst` run on several threads at once.
pub const Hooks = struct {
    /// Each function's AIR as analysis finishes it, which the backend then takes (see
    /// `PerThread.AirCaptureHook`).
    capture: ?*const PerThread.AirCaptureHook = null,
    /// What the backend generated for each function (see `PerThread.CodegenCaptureHook`).
    generated: ?*const PerThread.CodegenCaptureHook = null,
    /// The AIR instruction each MIR instruction comes from (see `codegen.MirOriginHook`).
    mir_origin: ?compiler.codegen.MirOriginHook = null,
    /// Each MIR instruction as the x86_64 backend adds it (see `CodeGen.add_inst_hook`).
    x86_64_added_inst: @TypeOf(CodeGen.add_inst_hook) = null,

    /// The hooks the compiler has now.
    fn installed() Hooks {
        return .{
            .capture = PerThread.air_capture_hook,
            .generated = PerThread.codegen_capture_hook,
            .mir_origin = compiler.codegen.mir_origin_hook,
            .x86_64_added_inst = CodeGen.add_inst_hook,
        };
    }

    /// Gives the compiler `hooks`, each in place of the one it has.
    fn install(hooks: Hooks) void {
        PerThread.air_capture_hook = hooks.capture;
        PerThread.codegen_capture_hook = hooks.generated;
        compiler.codegen.mir_origin_hook = hooks.mir_origin;
        CodeGen.add_inst_hook = hooks.x86_64_added_inst;
    }
};

/// Compiles `source` for `target_query` and emits the binary to `out_path`, with `hooks` reading
/// what the compiler produces. The source may import the `repl` module, as a session's lines do
/// (see `InputShape.ExpressionSource`). The analysis errors, if any, are rendered to `diag`; on
/// success the caller reads `out_path` from the filesystem.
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
    hooks: Hooks,
) !void {
    assert(source.len > 0);

    const io = env.io();
    {
        var arena_instance: std.heap.ArenaAllocator = .init(gpa);
        defer arena_instance.deinit();
        const arena = arena_instance.allocator();

        const environ_map = try Environment.environMap(arena);
        var dirs = try env.directories(arena, zig_lib, cache_dir, environ_map);
        defer env.closeDirectories(&dirs);

        try dirs.global_cache.handle.createDirPath(io, source_dir);
        var file = try dirs.global_cache.handle.createFile(io, source_path, .{ .truncate = true });
        defer file.close(io);
        var buffer: [256]u8 = undefined;
        var writer = file.writer(io, &buffer);
        try writer.interface.writeAll(source);
        try writer.interface.flush();
    }

    try compileRoot(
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
        true,
        hooks,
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
    try compileRoot(
        gpa,
        env,
        zig_lib,
        cache_dir,
        target_query,
        output_mode,
        root_dir,
        root_src_path,
        out_path,
        diag,
        false,
        .{},
    );
}

/// `compileFile`, with the `repl` module written to `root_dir` and added to the root module's
/// dependencies when `imports_repl` is set (see `Environment.addReplModule`), and `hooks` reading
/// what the compiler produces.
fn compileRoot(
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
    imports_repl: bool,
    hooks: Hooks,
) !void {
    assert(root_dir.len > 0);
    assert(root_src_path.len > 0);
    assert(out_path.len > 0);

    const io = env.io();
    var arena_instance: std.heap.ArenaAllocator = .init(gpa);
    defer arena_instance.deinit();
    const arena = arena_instance.allocator();

    const environ_map = try Environment.environMap(arena);
    var dirs = try env.directories(arena, zig_lib, cache_dir, environ_map);
    defer env.closeDirectories(&dirs);

    const thread_limit = Environment.threadLimit();
    try env.prepareThreads(thread_limit);
    const resolved_target = env.resolveTarget(arena, target_query);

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
    if (imports_repl) try env.addReplModule(arena, dirs, root_dir, root_mod, config);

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

    // ? The hooks are the compiler's process-wide ones, which a session's analysis uses between
    // compiles, so the compile's own replace them for its update alone.
    const hooks_before: Hooks = .installed();
    hooks.install();
    defer hooks_before.install();
    try comp.update(.none);

    var bundle = try comp.getAllErrorsAlloc();
    defer bundle.deinit(gpa);
    if (bundle.errorMessageCount() != 0) {
        try bundle.renderToWriter(.{}, diag);
        return error.CompileFailed;
    }
}
