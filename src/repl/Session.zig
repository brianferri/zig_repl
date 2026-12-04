//! A REPL session: one live `Compilation` driven by the real compiler.
//!
//! Each line is appended to a source file as a declaration, and an incremental `update` analyzes
//! the new declaration. An expression runs on the interpreter as a function body, and its value is
//! read back from the interpreter's memory (see `evalExpr`). Earlier lines stay in the file, so a
//! later line sees the bindings they introduced -- that is the session state.
//!
//! A line that fails analysis is rolled back out of the source file, so it does not poison the
//! lines that follow it.
//!
//! A process may run several sessions, each growing its own source directory. The interpreter's
//! body-capture hook is process-wide, so a session points it at itself before each update and run
//! (see `activate`).

const std = @import("std");
const compiler = @import("compiler");

const Compilation = compiler.Compilation;
const Module = compiler.Module;
const Zcu = compiler.Zcu;
const Type = compiler.Type;
const Value = compiler.Value;
const InternPool = compiler.InternPool;
const Environment = @import("env.zig").Environment;
const interp = @import("interp.zig");
const InputShape = @import("front.zig").InputShape;

const assert = std.debug.assert;
const Session = @This();

/// The most lines a session accepts.
pub const lines_max: u32 = 4096;

/// The last line of an output cut off at the end of the buffer it was written to.
pub const truncated_marker = "\n[output truncated]\n";

/// The file the session's lines are appended to, in its source directory.
const source_name = "session.zig";

/// The session's root file, in its source directory. It declares what std reads from the root
/// module, here the program's debug information (see `std.debug.SelfInfo`), and imports the lines'
/// file, so the lines' namespace contains only what the lines declare.
const root_name = "root.zig";
const root_source = "pub const debug = @import(\"" ++ repl_module_name ++ "\").debug;\n" ++
    "comptime { _ = @import(\"" ++ source_name ++ "\"); }\n";

/// The `repl` module, which the root file imports as `@import("repl")`: the prelude, in a
/// directory of that name in the session's source directory.
const repl_module_name = "repl";
const repl_module_root = "prelude.zig";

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

/// Stands up the session against the standard library at `zig_lib`, caching incremental state
/// under `cache_dir` and growing its source file in `source_dir`, a directory relative to the
/// global cache directory that no other live session uses. Heap-allocated so the `Io` it owns has
/// a stable address.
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
    self.line_count = 0;
    self.sink = .fixed(&self.sink_buf);
    self.interpreter = .init(gpa);
    self.interpreter.process.output = &self.sink;
    interp.register();
    self.activate();

    try self.standUp(zig_lib, cache_dir);
    self.intern_pool = &self.comp.zcu.?.intern_pool;

    return self;
}

pub fn deinit(self: *Session) void {
    if (interp.active == &self.interpreter) interp.active = null;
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

/// Points the interpreter's body-capture hook at this session, which it serves one session at a
/// time (see `interp.active`).
fn activate(self: *Session) void {
    interp.active = &self.interpreter;
}

/// Removes every line: the session declares nothing, and every container-level `var` is back at
/// its initializer. The next update drops the lines' analysis (see `interp.Interpreter.reset` for
/// what the interpreter retains).
pub fn reset(self: *Session) !void {
    self.interpreter.reset();
    self.source.clearRetainingCapacity();
    self.line_count = 0;
    try self.writeSource();
}

/// Evaluates `expr` and returns its value. The line runs as a function body, where the compiler
/// computes every comptime-known part as it does in any function, and the rest runs on the
/// interpreter (see `evalRuntime` and `InputShape.ExpressionSource`). A line whose result is
/// comptime-only, such as a type, doesn't have a runtime value, so its value comes from a
/// declaration's comptime initializer (see `evalComptime`). Earlier declarations stay in
/// scope, so `expr` may reference them; the update analyzes the body and every function it calls,
/// and reports their errors as it does for any source file.
pub fn evalExpr(self: *Session, expr: []const u8, diag: *std.Io.Writer) !Value {
    assert(expr.len > 0);
    try self.ensureLineFree(diag);

    const name = try self.lineName();
    defer self.gpa.free(name);

    const mark = self.source.items.len;
    var expression_source: InputShape.ExpressionSource = try .init(self.gpa, name, expr);
    defer expression_source.deinit(self.gpa);
    try self.appendAndUpdate(expression_source.text);

    const nav = try self.findNav(name) orelse return self.reject(mark, diag);
    const fn_value = self.resolveNav(nav) catch |err| switch (err) {
        error.AnalysisFail => return self.reject(mark, diag),
        else => |other| return other,
    };
    const fn_info = self.zcu().typeToFunc(fn_value.typeOf(self.zcu())).?;
    const return_ty: Type = .fromInterned(fn_info.return_type);
    if (return_ty.comptimeOnly(self.zcu())) {
        // ? The function's address errors for a comptime-only result, and the comptime
        // initializer reports the line's own errors.
        try self.rollback(mark);
        return self.evalComptime(name, expr, diag);
    }

    self.reportErrors(diag) catch |err| {
        try self.rollback(mark);
        return err;
    };
    return self.evalRuntime(fn_value, mark, diag);
}

/// Evaluates `expr` in a declaration's comptime scope, as the compiler evaluates a `const`
/// initializer, and returns its value (see `InputShape.comptimeExpressionSource`). A compile error
/// rejects the line, as it rejects the declaration in any source file.
fn evalComptime(self: *Session, name: []const u8, expr: []const u8, diag: *std.Io.Writer) !Value {
    const mark = self.source.items.len;
    const const_decl = try InputShape.comptimeExpressionSource(self.gpa, name, expr);
    defer self.gpa.free(const_decl);
    try self.appendAndUpdate(const_decl);

    const nav = try self.findNav(name) orelse return self.reject(mark, diag);
    return self.resolveNav(nav) catch |err| switch (err) {
        error.AnalysisFail => return self.reject(mark, diag),
        else => |other| return other,
    };
}

/// Runs the line's function, `fn_value`, on the interpreter and returns the value it yields. A run
/// that stops rolls the line back, with why it stopped rendered to `diag`.
fn evalRuntime(self: *Session, fn_value: Value, mark: usize, diag: *std.Io.Writer) !Value {
    self.sink.end = 0;
    self.activate();
    const result = run: {
        var guard = self.zcu().acquire();
        defer guard.release();
        break :run self.interpreter.run(guard.pt, fn_value.toIntern(), &.{});
    };
    return result catch |err| {
        try self.rollback(mark);
        if (err == error.OutOfMemory) return error.OutOfMemory;
        try self.reportRunFailure(err, diag);
        return error.AnalysisFailed;
    };
}

/// The name the next line's declaration takes, unique among the session's lines.
pub fn lineName(self: *Session) ![]u8 {
    return std.fmt.allocPrint(self.gpa, "__line{d}", .{self.line_count});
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
    switch (err) {
        error.Terminated, error.Unsupported => {
            try diag.print("error: {f}\n", .{self.interpreter.process.stop.?});
        },
        else => try diag.print("error: the interpreter stopped: {t}\n", .{err}),
    }
}

/// Renders the compiler's errors for the failed line to `diag` and rolls the line out of the
/// source, so the lines that follow it stay clean. Returns `error.AnalysisFailed` for the caller to
/// report a rejection. The errors are read before the rollback, while the analysis state still has
/// them.
fn reject(self: *Session, mark: usize, diag: *std.Io.Writer) !Value {
    self.reportErrors(diag) catch |err| switch (err) {
        error.AnalysisFailed => {},
        else => return err,
    };
    try self.rollback(mark);
    return error.AnalysisFailed;
}

/// Adds a declaration (`const`/`var`/`fn`/...) to the session; it binds a name for later lines
/// but doesn't yield a value. A statement terminator is supplied when the line needs one: a
/// `const`/`var` binding ends in `;`, and a `fn`/`test`/`comptime` body ends in `}`, so the parser
/// decides. A line that parses neither way goes in as written, so the compiler reports its error.
pub fn declare(self: *Session, source: []const u8, diag: *std.Io.Writer) !void {
    assert(source.len > 0);
    try self.ensureLineFree(diag);

    const trimmed = std.mem.trimEnd(u8, source, " \t\r\n");
    assert(trimmed.len > 0);
    const with_semicolon = try std.fmt.allocPrint(self.gpa, "{s};", .{trimmed});
    defer self.gpa.free(with_semicolon);
    const needs_semicolon = !try InputShape.parsesAsDeclarations(self.gpa, trimmed) and
        try InputShape.parsesAsDeclarations(self.gpa, with_semicolon);
    const decl = if (needs_semicolon) with_semicolon else trimmed;
    const line = try std.fmt.allocPrint(self.gpa, "{s}\n", .{decl});
    defer self.gpa.free(line);

    try self.append(line, diag);
}

/// Appends `decl` to the source file, runs one incremental analysis, and renders its errors to
/// `diag`. On failure the append is undone, so the next line analyzes a clean file.
fn append(self: *Session, decl: []const u8, diag: *std.Io.Writer) !void {
    const mark = self.source.items.len;
    try self.appendAndUpdate(decl);
    self.reportErrors(diag) catch |err| {
        try self.rollback(mark);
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
        try self.rollback(mark);
        return err;
    };
}

/// Drops the last appended declaration from the source file after a failed analysis. The file is
/// rewritten first, so a failed write leaves the source and the file agreeing.
fn rollback(self: *Session, mark: usize) !void {
    assert(mark <= self.source.items.len);
    assert(self.line_count > 0);
    try self.writeFile(self.source_path, self.source.items[0..mark]);
    self.source.shrinkRetainingCapacity(mark);
    self.line_count -= 1;
}

/// Builds the `Compilation` and brings the (empty) root file's namespace into existence, so
/// later declarations resolve against it.
fn standUp(self: *Session, zig_lib: []const u8, cache_dir: []const u8) !void {
    const io = self.io;
    const arena = self.arena_instance.allocator();

    const environ_map = try Environment.environMap(arena);
    self.dirs = try self.env.directories(arena, zig_lib, cache_dir, environ_map);
    const repl_module_dir = try std.fs.path.join(arena, &.{ self.source_dir, repl_module_name });
    try self.dirs.global_cache.handle.createDirPath(io, repl_module_dir);
    const repl_module_path = try std.fs.path.join(arena, &.{ repl_module_dir, repl_module_root });
    try self.writeFile(repl_module_path, @embedFile("prelude.zig"));
    const root_path = try std.fs.path.join(arena, &.{ self.source_dir, root_name });
    try self.writeFile(root_path, root_source);
    try self.writeSource();

    const thread_limit = Environment.threadLimit();
    try self.env.prepareThreads(thread_limit);
    const resolved_target = self.env.resolveTarget(arena, .{});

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
            .root_src_path = root_name,
        },
        .fully_qualified_name = "root",
        .cc_argv = &.{},
        .inherited = .{
            .resolved_target = resolved_target,
            .optimize_mode = .Debug,
            // ? The interpreter stores the program's debug information (see `interp.debug`), so
            // std sees an unstripped program and prints stack traces.
            .strip = false,
            // ? The interpreter runs the program, which Valgrind doesn't, so the program is built
            // as `-fno-valgrind` builds one.
            .valgrind = false,
        },
        .global = config,
        .parent = null,
    });
    // ? A dependency inherits the root module's options, as `main.createModule` creates one.
    const repl_mod = try Module.create(arena, .{
        .paths = .{
            .root = .{ .root = .global_cache, .sub_path = repl_module_dir },
            .root_src_path = repl_module_root,
        },
        .fully_qualified_name = repl_module_name,
        .cc_argv = &.{},
        .inherited = .{},
        .global = config,
        .parent = self.root_mod,
    });
    try self.root_mod.deps.put(arena, repl_module_name, repl_mod);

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
    }) catch |err| {
        std.log.err("failed to create the session's compilation: {t} ({f})", .{ err, create_diag });
        return err;
    };
    self.interpreter.zcu = self.comp.zcu.?;

    // ? The session's own files compile unless the REPL itself is broken, so their errors go to
    // standard error and the session fails to start.
    try self.comp.update(.none);
    var bundle = try self.comp.getAllErrorsAlloc();
    defer bundle.deinit(self.gpa);
    if (bundle.errorMessageCount() != 0) {
        try bundle.renderToStderr(io, .{}, .auto);
        return error.AnalysisFailed;
    }

    // ? No `@import` reaches the root file, so its root struct type is created here; the next
    // update analyzes its `comptime` block, which imports the lines' file.
    const file_index = self.zcu().module_roots.get(self.root_mod).?.unwrap().?;
    var active = self.zcu().acquire();
    defer active.release();
    try active.pt.ensureFilePopulated(file_index);
}

/// Finds the declaration named `name` in the public namespace of the lines' file, the file the root
/// file imports as `source_name`.
fn findNav(self: *Session, name: []const u8) !?InternPool.Nav.Index {
    const ip = &self.zcu().intern_pool;
    var active = self.zcu().acquire();
    defer active.release();

    const root_file_index = self.zcu().module_roots.get(self.root_mod).?.unwrap().?;
    const root_file = self.zcu().fileByIndex(root_file_index);
    const imported = active.pt.doImport(root_file, source_name) catch |err| switch (err) {
        error.OutOfMemory => |other| return other,
        // ? The root file imports the lines' file by this name (see `root_source`).
        error.ModuleNotFound, error.NonZigModule, error.IllegalZigImport => unreachable,
    };
    try active.pt.ensureFilePopulated(imported.file);
    const root_type: Type = .fromInterned(self.zcu().fileRootType(imported.file));
    const namespace = root_type.getNamespace(self.zcu()).unwrap().?;

    // ? A name the intern pool doesn't contain isn't any declaration's name.
    const interned = ip.getString(name).unwrap() orelse return null;
    const adapter: Zcu.Namespace.NameAdapter = .{ .zcu = self.zcu() };
    return self.zcu().namespacePtr(namespace).pub_decls.getKeyAdapted(interned, adapter);
}

/// Brings `nav`'s value up to date and returns it. Fails with `error.AnalysisFail` when the
/// declaration does not compile.
fn resolveNav(self: *Session, nav: InternPool.Nav.Index) !Value {
    var active = self.zcu().acquire();
    defer active.release();
    try active.pt.ensureNavValUpToDate(nav, null);
    return self.zcu().navValue(nav);
}

/// Returns the folded value of the declaration named `name` in the root file.
fn resolve(self: *Session, name: []const u8) !Value {
    const nav = try self.findNav(name) orelse return error.DeclNotFound;
    return self.resolveNav(nav);
}

/// Interprets the body of the function declared as `name`, running it on the runtime plane. A
/// `comptime` block takes the function's address, which references its body and every function it
/// calls for runtime analysis (see `Sema.maybeQueueFuncBodyAnalysis`), so the update analyzes
/// them, reports their errors to `diag`, and feeds each body to the interpreter through
/// `air_capture_hook`. Output the body emits lands in the session sink.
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
    _ = self.interpreter.run(guard.pt, func, &.{}) catch |err| {
        if (err == error.OutOfMemory) return error.OutOfMemory;
        try self.reportRunFailure(err, diag);
        return err;
    };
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

/// Writes `bytes` to `sub_path` in the global cache directory, replacing its contents.
fn writeFile(self: *Session, sub_path: []const u8, bytes: []const u8) !void {
    const cache = self.dirs.global_cache.handle;
    var file = try cache.createFile(self.io, sub_path, .{ .truncate = true });
    defer file.close(self.io);

    var buffer: [256]u8 = undefined;
    var writer = file.writer(self.io, &buffer);
    try writer.interface.writeAll(bytes);
    try writer.interface.flush();
}
