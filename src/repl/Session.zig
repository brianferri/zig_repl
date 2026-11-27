//! A REPL session: one live `Compilation` driven by the real compiler.
//!
//! Each line is appended to a source file as a declaration; an incremental `update` analyzes
//! the new declaration, and an expression's folded value is read back from the `InternPool`.
//! Earlier lines stay in the file, so a later line sees the bindings they introduced -- that is
//! the session state. Analysis is incremental, so a line's cost is independent of the history.
//!
//! A line that fails analysis is rolled back out of the source file, so it does not poison the
//! lines that follow it.
//!
//! A process may hold several sessions, each growing its own source directory. The interpreter's
//! body-capture hook and the output intrinsic are process-wide, so a session points them at itself
//! before each update and run (see `activate`).

const std = @import("std");
const compiler = @import("compiler");

const Compilation = compiler.Compilation;
const Module = compiler.Module;
const Zcu = compiler.Zcu;
const Type = compiler.Type;
const Value = compiler.Value;
const InternPool = compiler.InternPool;
const Environment = @import("env.zig").Environment;
const intrinsics = @import("intrinsics.zig");
const interp = @import("interp.zig");

const assert = std.debug.assert;
const Session = @This();

/// The most declarations a session holds.
pub const lines_max: u32 = 4096;

/// The last line of an output cut off at the end of the buffer it was written to.
pub const truncated_marker = "\n[output truncated]\n";

/// The session's source file, in its source directory.
const source_name = "repl.zig";

gpa: std.mem.Allocator,
/// The directory the session grows its source file in, relative to the global cache directory.
source_dir: []u8,
/// `source_name` in `source_dir`.
source_path: []const u8,
env: Environment,
io: std.Io,
arena_instance: std.heap.ArenaAllocator,
dirs: std.zig.Directories,
comp: *Compilation,
root_mod: *Module,
intern_pool: *InternPool,
source: std.ArrayList(u8),
line_count: u32,
sink_buf: [16 * 1024]u8,
sink: std.Io.Writer,
interpreter: interp.Interpreter,
/// The output intrinsic's name interned in this session's pool (see `intrinsics.write_byte_name`).
write_byte_name: InternPool.OptionalNullTerminatedString,
/// The page intrinsics' names interned in this session's pool (see `intrinsics.page_map_name`).
page_map_name: InternPool.OptionalNullTerminatedString,
page_unmap_name: InternPool.OptionalNullTerminatedString,

/// Stands up the session against the standard library at `zig_lib`, caching incremental state
/// under `cache_dir` and growing its source file in `source_dir`, a directory relative to the
/// global cache directory that no other live session uses. Heap-allocated so the `Io` it owns
/// keeps a stable address.
pub fn init(
    gpa: std.mem.Allocator,
    zig_lib: []const u8,
    cache_dir: []const u8,
    source_dir: []const u8,
) !*Session {
    assert(zig_lib.len > 0);
    assert(cache_dir.len > 0);
    assert(source_dir.len > 0);

    const self = try gpa.create(Session);
    errdefer gpa.destroy(self);

    self.gpa = gpa;
    self.env = Environment.init(gpa);
    self.io = self.env.io();
    self.arena_instance = .init(gpa);
    const arena = self.arena_instance.allocator();
    self.source_dir = try arena.dupe(u8, source_dir);
    self.source_path = try std.fs.path.join(arena, &.{ source_dir, source_name });
    self.source = .empty;
    try self.source.appendSlice(gpa, intrinsics.root_header);
    self.line_count = 0;
    self.sink = .fixed(&self.sink_buf);
    self.interpreter = .init(gpa);
    self.write_byte_name = .none;
    self.page_map_name = .none;
    self.page_unmap_name = .none;
    interp.register();
    self.activate();

    try self.standUp(zig_lib, cache_dir);
    self.intern_pool = &self.comp.zcu.?.intern_pool;

    {
        var guard = self.zcu().acquire();
        defer guard.release();
        self.write_byte_name = try self.internName(guard.pt.tid, intrinsics.write_byte_symbol);
        self.page_map_name = try self.internName(guard.pt.tid, intrinsics.page_map_symbol);
        self.page_unmap_name = try self.internName(guard.pt.tid, intrinsics.page_unmap_symbol);
    }
    self.activate();

    return self;
}

pub fn deinit(self: *Session) void {
    if (interp.active == &self.interpreter) interp.active = null;
    if (intrinsics.sink == &self.sink) intrinsics.sink = null;
    self.interpreter.deinit();
    self.comp.destroy();
    self.env.closeDirectories(&self.dirs);
    self.source.deinit(self.gpa);
    self.arena_instance.deinit();
    self.env.deinit();
    self.gpa.destroy(self);
}

pub fn zcu(self: *Session) *Zcu {
    return self.comp.zcu.?;
}

/// Points the interpreter's body-capture hook and the output intrinsic at this session, which
/// serve one session at a time (see `interp.active` and `intrinsics.sink`).
fn activate(self: *Session) void {
    interp.active = &self.interpreter;
    intrinsics.sink = &self.sink;
    intrinsics.write_byte_name = self.write_byte_name;
    intrinsics.page_map_name = self.page_map_name;
    intrinsics.page_unmap_name = self.page_unmap_name;
}

/// `symbol` interned in the session's pool.
fn internName(
    self: *Session,
    tid: Zcu.PerThread.Id,
    symbol: []const u8,
) !InternPool.OptionalNullTerminatedString {
    const name = try self.intern_pool.getOrPutString(
        self.gpa,
        self.io,
        tid,
        symbol,
        .no_embedded_nulls,
    );
    return name.toOptional();
}

/// Removes every line: the session declares nothing, and every container-level `var` is back at
/// its initializer. The next update drops the lines' analysis (see `interp.Interpreter.reset` for
/// what the interpreter keeps).
pub fn reset(self: *Session) !void {
    self.interpreter.reset();
    self.source.shrinkRetainingCapacity(intrinsics.root_header.len);
    self.line_count = 0;
    try self.writeSource();
}

/// Evaluates `expr` and returns its value, comptime first. The line is a declaration's comptime
/// initializer (see `evalComptime`), so `@inComptime()` holds and the compiler's comptime rules apply.
/// When the compiler rejects the initializer because evaluating it needs runtime, the line runs as a
/// function body instead (see `evalRuntime`). Earlier declarations stay in scope, so `expr` may
/// reference them.
pub fn evalExpr(self: *Session, expr: []const u8, diag: *std.Io.Writer) !Value {
    assert(expr.len > 0);
    try self.ensureLineFree(diag);

    const name = try std.fmt.allocPrint(self.gpa, "__line{d}", .{self.line_count});
    defer self.gpa.free(name);

    const mark = self.source.items.len;
    var comptime_diag: std.Io.Writer.Allocating = .init(self.gpa);
    defer comptime_diag.deinit();
    const comptime_value = self.evalComptime(name, expr, mark, &comptime_diag.writer) catch |err| {
        try diag.writeAll(comptime_diag.written());
        return err;
    };
    return comptime_value orelse self.evalRuntime(name, expr, mark, comptime_diag.written(), diag);
}

/// Evaluates `expr` in a declaration's comptime scope, as the compiler evaluates a `const` initializer,
/// and returns the folded value. Returns `null` when the compiler rejects the initializer because it
/// needs runtime (see `needsRuntime`), with that diagnostic rendered to `diag` and the line rolled
/// back; any other compile error rejects the line.
///
/// The `comptime` block references the line as a file references its own declarations, so the
/// compiler analyzes it and reports its errors, with their causes in other declarations, as it does
/// for any source file (see `std.start`).
fn evalComptime(self: *Session, name: []const u8, expr: []const u8, mark: usize, diag: *std.Io.Writer) !?Value {
    const const_decl = try std.fmt.allocPrint(self.gpa, "pub const {0s} = {1s};\ncomptime {{ _ = {0s}; }}\n", .{ name, expr });
    defer self.gpa.free(const_decl);
    try self.appendAndUpdate(const_decl);

    const nav = self.findNav(name) orelse return try self.reject(mark, diag);
    if (self.resolveNav(nav)) |value| return value else |err| switch (err) {
        error.AnalysisFail => {},
        else => return err,
    }
    if (!self.needsRuntime(nav)) return try self.reject(mark, diag);

    self.reportErrors(diag) catch |err| switch (err) {
        error.AnalysisFailed => {},
        else => return err,
    };
    self.rollback(mark);
    return null;
}

/// Whether the compiler rejected `nav`'s initializer because evaluating it at comptime needs runtime:
/// a runtime operation, a runtime value, or a call that only runs at runtime. Each such error explains
/// why its block is comptime with a note placed at the initializer, the source the compiler gives the
/// initializer's comptime reason (see `Sema.Block.explainWhyBlockIsComptime` and
/// `Zcu.PerThread.analyzeNavVal`).
fn needsRuntime(self: *Session, nav: InternPool.Nav.Index) bool {
    const z = self.zcu();
    const error_msg = z.failed_analysis.get(.wrap(.{ .nav_val = nav })) orelse return false;
    const decl_inst = z.intern_pool.getNav(nav).analysis.?.zir_index;
    for (error_msg.notes) |note| {
        const src = note.src_loc;
        if (src.baseline.inst == decl_inst and src.baseline.node == .main and
            src.offset == .node_offset_var_decl_init and src.offset.node_offset_var_decl_init == .zero) return true;
    }
    return false;
}

/// Evaluates `expr` as a function body and returns the value the interpreter yields. This is the
/// compiler's runtime context: the `comptime` keyword keeps its meaning inside `expr`, and an ill-typed
/// expression or call is rejected exactly as the compiler rejects it.
///
/// The `comptime` block takes the function's address, which references its body for runtime analysis
/// (see `Sema.maybeQueueFuncBodyAnalysis`), so the update analyzes the body and every function it
/// calls and reports their errors as it does for any source file. A comptime-only result has no
/// runtime evaluation, so for one the comptime initializer's diagnostic, `comptime_diagnostic`, is the
/// line's error.
fn evalRuntime(
    self: *Session,
    name: []const u8,
    expr: []const u8,
    mark: usize,
    comptime_diagnostic: []const u8,
    diag: *std.Io.Writer,
) !Value {
    const fn_decl = try std.fmt.allocPrint(self.gpa, "pub fn {0s}() @TypeOf({1s}) {{ return {1s}; }}\ncomptime {{ _ = &{0s}; }}\n", .{ name, expr });
    defer self.gpa.free(fn_decl);
    try self.append(fn_decl, diag);

    const nav = self.findNav(name) orelse return error.DeclNotFound;
    const fn_value = try self.resolveNav(nav);
    const return_ty: Type = .fromInterned(self.zcu().typeToFunc(fn_value.typeOf(self.zcu())).?.return_type);
    if (return_ty.comptimeOnly(self.zcu())) {
        try diag.writeAll(comptime_diagnostic);
        self.rollback(mark);
        return error.AnalysisFailed;
    }

    self.sink.end = 0;
    self.activate();
    const result = run: {
        var guard = self.zcu().acquire();
        defer guard.release();
        break :run self.interpreter.run(guard.pt, fn_value.toIntern(), &.{});
    };
    return result catch |err| {
        self.rollback(mark);
        if (err == error.OutOfMemory) return error.OutOfMemory;
        try self.reportRunFailure(err, diag);
        return error.AnalysisFailed;
    };
}

/// Fails with `error.AnalysisFailed`, the reason rendered to `diag`, when the session already has
/// `lines_max` lines.
fn ensureLineFree(self: *Session, diag: *std.Io.Writer) !void {
    assert(self.line_count <= lines_max);
    if (self.line_count < lines_max) return;
    try diag.print("error: the session is full ({d} lines)\n", .{lines_max});
    return error.AnalysisFailed;
}

/// Writes what the last run printed to `diag` and empties the sink. Output that filled the sink is
/// cut off there, and ends with `truncated_marker`.
pub fn takeOutput(self: *Session, diag: *std.Io.Writer) !void {
    const output = self.sink.buffered();
    try diag.writeAll(output);
    if (output.len == self.sink_buf.len) try diag.writeAll(truncated_marker);
    self.sink.end = 0;
}

/// Renders why a run stopped to `diag`, after what it printed before it stopped.
fn reportRunFailure(self: *Session, err: interp.Error, diag: *std.Io.Writer) !void {
    try self.takeOutput(diag);
    try diag.print("error: the interpreter stopped: {t}\n", .{err});
}

/// Renders the compiler's errors for the failed line to `diag` and rolls the line out of the source,
/// so the lines that follow it stay clean. Returns `error.AnalysisFailed` for the caller to report a
/// rejection. The errors are read before the rollback, while the analysis state holds them.
fn reject(self: *Session, mark: usize, diag: *std.Io.Writer) !Value {
    self.reportErrors(diag) catch |err| switch (err) {
        error.AnalysisFailed => {},
        else => return err,
    };
    self.rollback(mark);
    return error.AnalysisFailed;
}

/// Adds a declaration (`const`/`var`/`fn`/...) to the session; it binds a name for later lines
/// but yields no value. A statement terminator is supplied when the line needs one: a `const`/`var`
/// binding ends in `;`, while a `fn`/`test`/`comptime` body ends in `}`, so the parser decides. A
/// line that parses neither way goes in as written, so the compiler's error describes it.
pub fn declare(self: *Session, source: []const u8, diag: *std.Io.Writer) !void {
    assert(source.len > 0);
    try self.ensureLineFree(diag);

    const trimmed = std.mem.trimEnd(u8, source, " \t\r\n");
    assert(trimmed.len > 0);
    const with_semicolon = try std.fmt.allocPrint(self.gpa, "{s};", .{trimmed});
    defer self.gpa.free(with_semicolon);
    const needs_semicolon = !try self.parsesAsDeclaration(trimmed) and
        try self.parsesAsDeclaration(with_semicolon);
    const decl = if (needs_semicolon) with_semicolon else trimmed;
    const line = try std.fmt.allocPrint(self.gpa, "{s}\n", .{decl});
    defer self.gpa.free(line);

    try self.append(line, diag);
}

/// Whether `source` parses as complete top-level declarations on its own. A binding missing its
/// `;` fails to parse, which is how `declare` learns to supply one.
fn parsesAsDeclaration(self: *Session, source: []const u8) !bool {
    const sentinel = try self.gpa.allocSentinel(u8, source.len, 0);
    defer self.gpa.free(sentinel);
    @memcpy(sentinel, source);

    var tree = try std.zig.Ast.parse(self.gpa, sentinel, .{ .mode = .zig });
    defer tree.deinit(self.gpa);
    return tree.errors.len == 0;
}

/// Appends `decl` to the source file, runs one incremental analysis, and renders its errors to `diag`.
/// On failure the append is undone, so the next line analyzes a clean file.
fn append(self: *Session, decl: []const u8, diag: *std.Io.Writer) !void {
    const mark = self.source.items.len;
    try self.appendAndUpdate(decl);
    self.reportErrors(diag) catch |err| {
        self.rollback(mark);
        return err;
    };
}

/// Appends `decl` to the source file and runs one incremental analysis, leaving its errors recorded
/// for the caller to inspect. A failed update undoes the append.
fn appendAndUpdate(self: *Session, decl: []const u8) !void {
    // ? Every caller checks for a free line first (see `ensureLineFree`).
    assert(self.line_count < lines_max);
    const mark = self.source.items.len;
    try self.source.appendSlice(self.gpa, decl);
    self.line_count += 1;
    try self.writeSource();
    self.sink.end = 0;

    self.activate();
    self.comp.update(.none) catch |err| {
        self.rollback(mark);
        return err;
    };
}

/// Drops the last appended declaration from the source file after a failed analysis.
fn rollback(self: *Session, mark: usize) void {
    assert(mark <= self.source.items.len);
    assert(self.line_count > 0);
    self.source.shrinkRetainingCapacity(mark);
    self.line_count -= 1;
    self.writeSource() catch {};
}

/// Builds the `Compilation` and brings the (empty) root file's namespace into existence, so
/// later declarations resolve against it.
fn standUp(self: *Session, zig_lib: []const u8, cache_dir: []const u8) !void {
    const io = self.io;
    const arena = self.arena_instance.allocator();

    const environ_map = try arena.create(std.process.Environ.Map);
    environ_map.* = try (std.process.Environ.empty).createMap(arena);
    const cwd_path = try std.zig.getResolvedCwd(io, arena);

    self.dirs = try self.env.directories(arena, zig_lib, cache_dir, environ_map, cwd_path);
    try self.dirs.global_cache.handle.createDirPath(io, self.source_dir);
    const prelude = try std.fs.path.join(arena, &.{ self.source_dir, intrinsics.prelude_path });
    try self.writeFile(prelude, intrinsics.prelude);
    try self.writeSource();

    const thread_limit: usize = @max(std.Thread.getCpuCount() catch 1, 1);
    try self.env.prepareThreads(thread_limit);

    const resolved_target: Module.ResolvedTarget = .{
        .result = std.zig.resolveTargetQueryOrFatal(io, arena, .{}),
        .is_native_os = true,
        .is_native_abi = true,
        .is_explicit_dynamic_linker = false,
    };

    const config = try Compilation.Config.resolve(.{
        .output_mode = .Obj,
        .resolved_target = resolved_target,
        .is_test = false,
        .have_zcu = true,
        .emit_bin = false,
        .root_optimize_mode = .Debug,
        .use_llvm = false,
        .use_lld = false,
        .use_clang = false,
        .incremental = true,
    });

    self.root_mod = try Module.create(arena, .{
        .paths = .{
            .root = .{ .root = .global_cache, .sub_path = self.source_dir },
            .root_src_path = source_name,
        },
        .fully_qualified_name = "root",
        .cc_argv = &.{},
        .inherited = .{
            .resolved_target = resolved_target,
            .optimize_mode = .Debug,
            .strip = true,
        },
        .global = config,
        .parent = null,
    });

    var create_diag: Compilation.CreateDiagnostic = undefined;
    self.comp = Compilation.create(self.gpa, arena, io, &create_diag, .{
        .dirs = self.dirs,
        .root_name = "repl",
        .config = config,
        .root_mod = self.root_mod,
        .main_mod = self.root_mod,
        .emit_bin = .no,
        .thread_limit = thread_limit,
        .cache_mode = .incremental,
        .environ_map = environ_map,
        .skip_linker_dependencies = true,
    }) catch |err| std.process.fatal("failed to create compilation: {t} ({f})", .{ err, create_diag });
    self.interpreter.zcu = self.comp.zcu.?;

    var err_buffer: [4096]u8 = undefined;
    var stderr = std.Io.File.stderr().writer(io, &err_buffer);
    try self.comp.update(.none);
    try self.reportErrors(&stderr.interface);

    // ? No `@import` reaches the root file, so its root struct type is created here; after this,
    // `update`'s changed-file pass re-scans the namespace as declarations are appended.
    const file_index = self.zcu().module_roots.get(self.root_mod).?.unwrap().?;
    var active = self.zcu().acquire();
    defer active.release();
    try active.pt.ensureFilePopulated(file_index);
}

/// Finds the declaration named `name` in the root file's public namespace, returning its `Nav`.
fn findNav(self: *Session, name: []const u8) ?InternPool.Nav.Index {
    const z = self.zcu();
    const ip = &z.intern_pool;

    const file_index = z.module_roots.get(self.root_mod).?.unwrap().?;
    const root_ty = z.fileRootType(file_index);
    assert(root_ty != .none);
    const namespace = Type.fromInterned(root_ty).getNamespace(z).unwrap().?;

    var active = z.acquire();
    defer active.release();
    for (z.namespacePtr(namespace).pub_decls.keys()) |nav| {
        if (std.mem.eql(u8, ip.getNav(nav).name.toSlice(ip), name)) return nav;
    }
    return null;
}

/// Brings `nav`'s value up to date and returns it. Fails with `error.AnalysisFail` when the
/// declaration does not compile.
fn resolveNav(self: *Session, nav: InternPool.Nav.Index) !Value {
    const z = self.zcu();
    var active = z.acquire();
    defer active.release();
    try active.pt.ensureNavValUpToDate(nav, null);
    return z.navValue(nav);
}

/// Returns the folded value of the declaration named `name` in the root file.
fn resolve(self: *Session, name: []const u8) !Value {
    const nav = self.findNav(name) orelse return error.DeclNotFound;
    return self.resolveNav(nav);
}

/// Interprets the body of the function declared as `name`, running it on the runtime plane. A
/// `comptime` block takes the function's address, which references its body and every function it
/// calls for runtime analysis (see `Sema.maybeQueueFuncBodyAnalysis`), so the update analyzes them,
/// reports their errors to `diag`, and feeds each body to the interpreter through `air_capture_hook`.
/// Output the body emits lands in the session sink.
pub fn run(self: *Session, name: []const u8, diag: *std.Io.Writer) !void {
    try self.ensureLineFree(diag);
    const reference = try std.fmt.allocPrint(self.gpa, "comptime {{ _ = &{s}; }}\n", .{name});
    defer self.gpa.free(reference);
    try self.append(reference, diag);

    const func = (try self.resolve(name)).toIntern();
    self.sink.end = 0;
    self.activate();
    var guard = self.zcu().acquire();
    defer guard.release();
    _ = try self.interpreter.run(guard.pt, func, &.{});
}

/// Renders the pending compilation errors to `diag`. Returns `error.AnalysisFailed` when any were
/// written, so the caller can report the line as failed.
fn reportErrors(self: *Session, diag: *std.Io.Writer) !void {
    var bundle = try self.comp.getAllErrorsAlloc();
    defer bundle.deinit(self.gpa);
    if (bundle.errorMessageCount() == 0) return;

    try bundle.renderToWriter(.{}, diag);
    return error.AnalysisFailed;
}

fn writeSource(self: *Session) !void {
    try self.writeFile(self.source_path, self.source.items);
}

/// Writes `bytes` to `sub_path` in the global cache directory, replacing what it held.
fn writeFile(self: *Session, sub_path: []const u8, bytes: []const u8) !void {
    var file = try self.dirs.global_cache.handle.createFile(self.io, sub_path, .{ .truncate = true });
    defer file.close(self.io);

    var buffer: [256]u8 = undefined;
    var writer = file.writer(self.io, &buffer);
    try writer.interface.writeAll(bytes);
    try writer.interface.flush();
}
