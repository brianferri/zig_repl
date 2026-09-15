//! Validates the interpreter against the same expression comptime-folded by the build's own zig compiler.

const std = @import("std");
const Io = std.Io;
const eval = @import("../eval.zig");
const InputShape = @import("../front/InputShape.zig");
const Session = @import("../Session.zig");
const InternPool = @import("../sema/InternPool.zig");
const Value = @import("../sema/Value.zig");
const render = @import("../render/Value.zig");
const NativeModuleSource = @import("../module/Native.zig");
const LayeredModuleSource = @import("../module/Layered.zig");
const WriterIo = @import("../io/writer_io.zig");
const corpus = @import("corpus.zig");
const build_options = @import("build_options");

pub const Case = struct {
    src: []const []const u8,
    want: ?[]const u8 = null,
    /// Literal expected output, for values zig has no comparable form for (build-specific names, divergences).
    rendered: ?[]const u8 = null,
    reject: bool = false,
    /// A reject that zig itself accepts: a deliberate divergence, skipped and excluded from the oracle.
    skip: bool = false,
    /// How the reject-oracle should evaluate this case, matching how the interpreter does. Most rejects
    /// hold in any context (default); a rejection specific to runtime type rules (a narrowing coercion of
    /// a function parameter) needs the runtime function body the interpreter wraps a top-level expression in.
    ctx: OracleCtx = .comptime_fold,

    pub const OracleCtx = enum { comptime_fold, runtime_body };
};

pub fn want(comptime v: anytype) []const u8 {
    return std.fmt.comptimePrint("{any}", .{v});
}

pub fn check(gpa: std.mem.Allocator, cases: []const Case) !void {
    var oracle_diverged = false;
    for (cases) |case| {
        if (case.skip) continue;
        if (case.reject) {
            if (replRun(gpa, case.src, null)) |out| {
                gpa.free(out);
                std.debug.print("expected rejection but evaluated: {s}\n", .{case.src[case.src.len - 1]});
                return error.TestUnexpectedSuccess;
            } else |_| {}
            if (build_options.reject_oracle and !try zigRejects(gpa, case.src, case.ctx)) {
                std.debug.print("REPL rejects but zig accepts: {s}\n", .{case.src[case.src.len - 1]});
                oracle_diverged = true;
            }
        } else {
            const actual = try replRun(gpa, case.src, null);
            defer gpa.free(actual);
            std.testing.expectEqualStrings(normalize(case.want orelse case.rendered.?), normalize(actual)) catch |err| {
                std.debug.print("mismatch for: {s}\n", .{case.src[case.src.len - 1]});
                return err;
            };
        }
    }
    if (oracle_diverged) return error.RejectOracleDiverged;
}

fn normalize(text: []const u8) []const u8 {
    return std.mem.trim(u8, text, " \r\n\t");
}

fn zigRejects(gpa: std.mem.Allocator, src: []const []const u8, ctx: Case.OracleCtx) !bool {
    var io_instance: Io.Threaded = .init(gpa, .{});
    defer io_instance.deinit();
    const io = io_instance.io();

    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();

    var program: Io.Writer.Allocating = .init(gpa);
    defer program.deinit();
    switch (ctx) {
        .comptime_fold => {
            for (src[0 .. src.len - 1]) |decl| try program.writer.print("{s}\n", .{decl});
            try program.writer.print("comptime {{ _ = {s}; }}\n", .{src[src.len - 1]});
        },
        // Match the interpreter's runtime evaluation: prior lines at file scope, the final line wrapped in
        // the same runtime function body, so a runtime-only rejection is checked against the same boundary.
        .runtime_body => {
            var injection: Io.Writer.Allocating = .init(gpa);
            defer injection.deinit();
            for (src[0 .. src.len - 1]) |decl| try injection.writer.print("{s}\n", .{decl});
            var wrapped = try InputShape.wrapWithInjection(gpa, injection.written(), src[src.len - 1]);
            defer wrapped.deinit(gpa);
            try program.writer.print("{s}\n", .{wrapped.text});
            if (wrapped.shape == .expression) try program.writer.print("comptime {{ _ = &{s}; }}\n", .{InputShape.expression_decl_name});
        },
    }
    try tmp.dir.writeFile(io, .{ .sub_path = "reject.zig", .data = program.written() });

    const result = std.process.run(gpa, io, .{
        .argv = &.{ build_options.zig_exe, "build-obj", "reject.zig", "-femit-bin=reject.o", "--cache-dir", "cache", "--global-cache-dir", "cache" },
        .cwd = .{ .dir = tmp.dir },
    }) catch |err| {
        std.debug.print("reject oracle could not run zig for '{s}': {s}\n", .{ src[src.len - 1], @errorName(err) });
        return err;
    };
    defer gpa.free(result.stdout);
    defer gpa.free(result.stderr);

    return !(result.term == .exited and result.term.exited == 0);
}

/// Pins the REPL's own diagnostic wording (a `.reject` case only checks that it rejects), so these
/// live in the test body, not the data table.
pub fn expectDiagnostic(gpa: std.mem.Allocator, inputs: []const []const u8, needle: []const u8) !void {
    var io_instance: Io.Threaded = .init(gpa, .{});
    defer io_instance.deinit();
    const io = io_instance.io();
    var root = try std.Io.Dir.openDirAbsolute(io, @import("build_options").zig_std_dir, .{});
    defer root.close(io);
    var native: NativeModuleSource = .{ .io = io, .root = root };

    var pool = try InternPool.init(gpa);
    defer pool.deinit();
    const ns = try pool.createNamespace(gpa, .{});
    var session = Session.init(gpa, &pool, ns);
    defer session.deinit();
    session.module_source = &native.interface;

    var diag: Io.Writer.Allocating = .init(gpa);
    defer diag.deinit();

    var rejected = false;
    for (inputs) |source| {
        _ = eval.run(&session, source, &diag.writer) catch |err| switch (err) {
            error.ParseError, error.ZirError, error.AnalysisFail => {
                rejected = true;
                break;
            },
            else => return err,
        };
    }
    try std.testing.expect(rejected);
    if (std.mem.indexOf(u8, diag.written(), needle) == null) {
        std.debug.print("diagnostic did not contain '{s}':\n{s}\n", .{ needle, diag.written() });
        return error.TestDiagnosticMismatch;
    }
}

// Run generated zig through the evaluator, discarding results -- what matters is that the evaluator
// stays live and leak-free across every input. `zig build test` replays the seed corpus; `--fuzz`
// drives generation for real.
test "fuzz: the evaluator survives arbitrary zig source" {
    try std.testing.fuzz({}, fuzzEval, .{ .corpus = corpus.seeds });
}

test "fuzz-harness: a pathological comptime allocation fails gracefully" {
    var capped: CappedAllocator = .{ .child = std.testing.allocator, .max_alloc_bytes = 512 * 1024 * 1024 };
    const gpa = capped.allocator();
    const out = replRun(gpa, &.{"-306690 <<| 95721572180"}, null) catch return;
    gpa.free(out);
}

// Exercise the runtime store/load path directly, since the generic fuzzer almost never assembles a
// top-level `var` with stores reaching into it. The grammar stays well-defined, so a value that
// disagrees with the shadow model is a real defect, not generated undefined behavior.
test "fuzz: runtime mutable-global store/load round-trips" {
    try std.testing.fuzz({}, fuzzRuntime, .{});
}

// Exercise the intrinsic heap: allocate a slice, zero it by reference, store through random indices, and
// read one back. The grammar stays well-defined (bounds hold, every element is initialized), so a read
// that disagrees with the shadow model is a real defect in the allocator, slice indexing, or by-ref
// iteration path.
test "fuzz: intrinsic-heap alloc, by-ref init, and indexed store/load round-trips" {
    try std.testing.fuzz({}, fuzzHeap, .{});
}

fn fuzzHeap(_: void, smith: *std.testing.Smith) anyerror!void {
    var capped: CappedAllocator = .{ .child = std.testing.allocator, .max_alloc_bytes = 512 * 1024 * 1024 };
    const gpa = capped.allocator();
    var io_instance: Io.Threaded = .init(gpa, .{});
    defer io_instance.deinit();
    var prog: Io.Writer.Allocating = .init(gpa);
    defer prog.deinit();
    const expected = genHeapProgram(smith, &prog.writer) catch return;
    const out = replRun(gpa, &.{prog.written()}, io_instance.io()) catch return;
    defer gpa.free(out);
    var expected_buf: [32]u8 = undefined;
    const expected_str = std.fmt.bufPrint(&expected_buf, "{d}", .{expected}) catch return;
    std.testing.expectEqualStrings(expected_str, normalize(out)) catch |err| {
        std.debug.print("heap store/load mismatch for:\n{s}\n", .{prog.written()});
        return err;
    };
}

/// Emit a program that allocates a `[]u32` from the intrinsic heap, initializes it by reference, stores
/// through random in-bounds indices, and reads one back, returning the value that read must produce.
fn genHeapProgram(smith: *std.testing.Smith, w: *Io.Writer) !u64 {
    const max_ops = 8;
    var model = [_]u32{ 0, 0, 0, 0 };
    const len = smith.index(model.len) + 1;
    try w.writeAll("blk: {\n");
    try w.writeAll("const gpa = @import(\"root\").std_options_allocator;\n");
    try w.print("const s = try gpa.alloc(u32, {d});\n", .{len});
    try w.writeAll("defer gpa.free(s);\n");
    try w.writeAll("for (s) |*e| e.* = 0;\n");
    for (0..max_ops) |_| {
        if (smith.eos()) break;
        const i = smith.index(len);
        model[i] = smith.value(u32);
        try w.print("s[{d}] = {d};\n", .{ i, model[i] });
    }
    const r = smith.index(len);
    try w.print("break :blk s[{d}];\n}}", .{r});
    return model[r];
}

fn fuzzRuntime(_: void, smith: *std.testing.Smith) anyerror!void {
    var capped: CappedAllocator = .{ .child = std.testing.allocator, .max_alloc_bytes = 512 * 1024 * 1024 };
    const gpa = capped.allocator();
    var prog: Io.Writer.Allocating = .init(gpa);
    defer prog.deinit();
    const expected = genRuntimeProgram(smith, &prog.writer) catch return;
    // A rejected run means the REPL does not yet support the generated combination; that
    // is not a store/load defect, so tolerate it. A run that succeeds must round-trip.
    const out = replRun(gpa, &.{prog.written()}, null) catch return;
    defer gpa.free(out);
    var expected_buf: [32]u8 = undefined;
    const expected_str = std.fmt.bufPrint(&expected_buf, "{d}", .{expected}) catch return;
    std.testing.expectEqualStrings(expected_str, normalize(out)) catch |err| {
        std.debug.print("runtime store/load mismatch for:\n{s}\n", .{prog.written()});
        return err;
    };
}

/// Emit a program that stores through a field/element/optional chain and reads one location back,
/// returning the value that read must produce. Indices stay in bounds and the optional stays
/// non-null, so the program is always well-defined.
fn genRuntimeProgram(smith: *std.testing.Smith, w: *Io.Writer) !u64 {
    const Shape = enum { scalar, array, record, nested_record, matrix, optional };
    const max_ops = 8;
    switch (smith.value(Shape)) {
        .scalar => {
            var model: u32 = 0;
            try w.writeAll("var g: u32 = 0;\nblk: {\n");
            for (0..max_ops) |_| {
                if (smith.eos()) break;
                model = smith.value(u32);
                try w.print("g = {d};\n", .{model});
            }
            try w.writeAll("break :blk g;\n}");
            return model;
        },
        .array => {
            var model = [_]u32{ 0, 0, 0, 0 };
            try w.writeAll("var g: [4]u32 = .{ 0, 0, 0, 0 };\nblk: {\n");
            for (0..max_ops) |_| {
                if (smith.eos()) break;
                const i = smith.index(model.len);
                model[i] = smith.value(u32);
                try w.print("g[{d}] = {d};\n", .{ i, model[i] });
            }
            const r = smith.index(model.len);
            try w.print("break :blk g[{d}];\n}}", .{r});
            return model[r];
        },
        .record => {
            var model = [_]u32{ 0, 0 };
            try w.writeAll("var g: struct { a: u32, b: u32 } = .{ .a = 0, .b = 0 };\nblk: {\n");
            for (0..max_ops) |_| {
                if (smith.eos()) break;
                const f = smith.index(model.len);
                model[f] = smith.value(u32);
                try w.print("g.{c} = {d};\n", .{ @as(u8, 'a') + @as(u8, @intCast(f)), model[f] });
            }
            const r = smith.index(model.len);
            try w.print("break :blk g.{c};\n}}", .{@as(u8, 'a') + @as(u8, @intCast(r))});
            return model[r];
        },
        .nested_record => {
            var model: u32 = 0;
            try w.writeAll("var g: struct { p: struct { w: u32 } } = .{ .p = .{ .w = 0 } };\nblk: {\n");
            for (0..max_ops) |_| {
                if (smith.eos()) break;
                model = smith.value(u32);
                if (smith.value(bool))
                    try w.print("g.p.w = {d};\n", .{model})
                else
                    try w.print("g.p = .{{ .w = {d} }};\n", .{model});
            }
            try w.writeAll("break :blk g.p.w;\n}");
            return model;
        },
        .matrix => {
            var model = [_][2]u32{ .{ 0, 0 }, .{ 0, 0 } };
            try w.writeAll("var g: [2][2]u32 = .{ .{ 0, 0 }, .{ 0, 0 } };\nblk: {\n");
            for (0..max_ops) |_| {
                if (smith.eos()) break;
                const i = smith.index(model.len);
                const j = smith.index(model[i].len);
                model[i][j] = smith.value(u32);
                try w.print("g[{d}][{d}] = {d};\n", .{ i, j, model[i][j] });
            }
            const ri = smith.index(model.len);
            const rj = smith.index(model[ri].len);
            try w.print("break :blk g[{d}][{d}];\n}}", .{ ri, rj });
            return model[ri][rj];
        },
        .optional => {
            var model: u32 = 0;
            // Init non-null and only ever store the payload, so `g.?` stays defined.
            try w.writeAll("var g: ?u32 = 0;\nblk: {\n");
            for (0..max_ops) |_| {
                if (smith.eos()) break;
                model = smith.value(u32);
                try w.print("g.? = {d};\n", .{model});
            }
            try w.writeAll("break :blk g.?;\n}");
            return model;
        },
    }
}

fn fuzzEval(_: void, smith: *std.testing.Smith) anyerror!void {
    var capped: CappedAllocator = .{ .child = std.testing.allocator, .max_alloc_bytes = 512 * 1024 * 1024 };
    const gpa = capped.allocator();
    const token_smith = try gpa.create(std.zig.TokenSmith);
    defer gpa.destroy(token_smith);
    token_smith.* = .gen(smith);
    survive(gpa, token_smith.source()) catch {};
}

/// Feed generated source into a fresh session line by line, discarding values and swallowing analysis
/// rejections, so a run exercises session persistence the same way an interactive session does. A
/// capped allocation abandons the session; a crash or a leak is the signal the fuzzer hunts.
fn survive(gpa: std.mem.Allocator, src: []const u8) !void {
    var io_instance: Io.Threaded = .init(gpa, .{});
    defer io_instance.deinit();
    const io = io_instance.io();
    var root = try std.Io.Dir.openDirAbsolute(io, build_options.zig_std_dir, .{});
    defer root.close(io);
    var native: NativeModuleSource = .{ .io = io, .root = root };

    var pool = try InternPool.init(gpa);
    defer pool.deinit();
    const ns = try pool.createNamespace(gpa, .{});
    var session = Session.init(gpa, &pool, ns);
    defer session.deinit();
    session.module_source = &native.interface;

    var diag: Io.Writer.Allocating = .init(gpa);
    defer diag.deinit();

    var it = std.mem.splitScalar(u8, src, '\n');
    while (it.next()) |line| {
        if (line.len == 0) continue; // eval.run requires non-empty input (the REPL never feeds it a blank line)
        _ = eval.run(&session, line, &diag.writer) catch |err| switch (err) {
            error.ParseError, error.ZirError, error.AnalysisFail => continue,
            else => return err,
        };
    }
}

/// Wraps a child allocator, failing any single allocation or in-place grow over `max_alloc_bytes` instead
/// of forwarding it, so a pathological comptime request (gigabytes in one alloc) becomes
/// `error.OutOfMemory` immediately. Frees and shrinks pass
/// straight through, so the child's leak tracking stays intact.
const CappedAllocator = struct {
    child: std.mem.Allocator,
    max_alloc_bytes: usize,

    fn alloc(ctx: *anyopaque, len: usize, alignment: std.mem.Alignment, ret_addr: usize) ?[*]u8 {
        const self: *CappedAllocator = @ptrCast(@alignCast(ctx));
        if (len > self.max_alloc_bytes) return null;
        return self.child.rawAlloc(len, alignment, ret_addr);
    }
    fn resize(ctx: *anyopaque, memory: []u8, alignment: std.mem.Alignment, new_len: usize, ret_addr: usize) bool {
        const self: *CappedAllocator = @ptrCast(@alignCast(ctx));
        if (new_len > self.max_alloc_bytes) return false;
        return self.child.rawResize(memory, alignment, new_len, ret_addr);
    }
    fn remap(ctx: *anyopaque, memory: []u8, alignment: std.mem.Alignment, new_len: usize, ret_addr: usize) ?[*]u8 {
        const self: *CappedAllocator = @ptrCast(@alignCast(ctx));
        if (new_len > self.max_alloc_bytes) return null;
        return self.child.rawRemap(memory, alignment, new_len, ret_addr);
    }
    fn free(ctx: *anyopaque, memory: []u8, alignment: std.mem.Alignment, ret_addr: usize) void {
        const self: *CappedAllocator = @ptrCast(@alignCast(ctx));
        self.child.rawFree(memory, alignment, ret_addr);
    }

    const vtable: std.mem.Allocator.VTable = .{ .alloc = alloc, .resize = resize, .remap = remap, .free = free };

    fn allocator(self: *CappedAllocator) std.mem.Allocator {
        return .{ .ptr = self, .vtable = &vtable };
    }
};

/// Run `inputs` through a fresh session and return the rendered last value. The
/// session is wired to the real std library, so cases using `@import("std")` (e.g.
/// `@reduce`, whose op is a `std.builtin.ReduceOp`) resolve.
fn replRun(gpa: std.mem.Allocator, inputs: []const []const u8, runtime_io: ?std.Io) ![]u8 {
    var io_instance: Io.Threaded = .init(gpa, .{});
    defer io_instance.deinit();
    const io = runtime_io orelse io_instance.io();
    var root = try std.Io.Dir.openDirAbsolute(io, @import("build_options").zig_std_dir, .{});
    defer root.close(io);
    var native: NativeModuleSource = .{ .io = io, .root = root };

    var pool = try InternPool.init(gpa);
    defer pool.deinit();
    const ns = try pool.createNamespace(gpa, .{});
    var session = Session.init(gpa, &pool, ns);
    defer session.deinit();
    session.module_source = &native.interface;
    // A runtime Io installs the intrinsic services (Io, heap), so a case reaching them passes one; the
    // rest pass null to skip the per-session install of the intrinsic module.
    session.runtime.io = runtime_io;

    var diag: Io.Writer.Allocating = .init(gpa);
    defer diag.deinit();

    var last_value: ?Value = null;
    for (inputs) |source| {
        last_value = (try eval.run(&session, source, &diag.writer)).value;
    }
    const value = last_value orelse return error.NoValue;

    var out_buf: [4096]u8 = undefined;
    var out_writer = Io.Writer.fixed(&out_buf);
    // Render with the session, like the interactive REPL, so struct values print their field names.
    try render.render(value, &pool, &session, &out_writer);
    return gpa.dupe(u8, std.mem.trimEnd(u8, out_writer.buffered(), "\n"));
}

// The interpreter performs the `__repl_write` leaf against the host Io, captured here by a `WriterIo`.
// The extern and call stand in for the Io helper, exercising the sink without the full `std.debug.print` stack.
test "runtime I/O: __repl_write emits its argument bytes to the session sink" {
    const gpa = std.testing.allocator;
    var io_instance: Io.Threaded = .init(gpa, .{});
    defer io_instance.deinit();
    const io = io_instance.io();
    var root = try std.Io.Dir.openDirAbsolute(io, @import("build_options").zig_std_dir, .{});
    defer root.close(io);
    var native: NativeModuleSource = .{ .io = io, .root = root };

    var pool = try InternPool.init(gpa);
    defer pool.deinit();
    const ns = try pool.createNamespace(gpa, .{});
    var session = Session.init(gpa, &pool, ns);
    defer session.deinit();
    session.module_source = &native.interface;

    var out: Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    var host: WriterIo = .{ .writer = &out.writer };
    session.runtime.io = host.io();
    var diag: Io.Writer.Allocating = .init(gpa);
    defer diag.deinit();

    _ = try eval.run(&session, "extern fn __repl_write(fd: i64, ptr: [*]const u8, len: usize) void;", &diag.writer);
    _ = try eval.run(&session, "blk: { __repl_write(2, \"Hi\", 2); break :blk 0; }", &diag.writer);
    try std.testing.expectEqualStrings("Hi", out.written());
}

// The full `std.debug.print` stack, end to end. Reaching the write leaf requires folding the
// comptime-required `@Int` operands inside `std.Progress`, so this guards that path.
test "runtime I/O: std.debug.print emits formatted bytes to the session sink" {
    const gpa = std.testing.allocator;
    var io_instance: Io.Threaded = .init(gpa, .{});
    defer io_instance.deinit();
    const io = io_instance.io();
    var root = try std.Io.Dir.openDirAbsolute(io, @import("build_options").zig_std_dir, .{});
    defer root.close(io);
    var native: NativeModuleSource = .{ .io = io, .root = root };

    var pool = try InternPool.init(gpa);
    defer pool.deinit();
    const ns = try pool.createNamespace(gpa, .{});
    var session = Session.init(gpa, &pool, ns);
    defer session.deinit();
    session.module_source = &native.interface;

    var out: Io.Writer.Allocating = .init(gpa);
    defer out.deinit();
    var host: WriterIo = .{ .writer = &out.writer };
    session.runtime.io = host.io();
    var diag: Io.Writer.Allocating = .init(gpa);
    defer diag.deinit();

    _ = try eval.run(&session, "const std = @import(\"std\");", &diag.writer);
    _ = try eval.run(&session, "std.debug.print(\"Hi {d}!\\n\", .{42})", &diag.writer);
    try std.testing.expectEqualStrings("Hi 42!\n", out.written());
}

// The clock read-back materializes `Io.Clock.now` (via `__repl_now`) as a runtime `i64`. It's real time,
// so the case asserts a derived boolean: a `.real` reading is past 2020, and consecutive `.awake` readings
// don't go backwards.
test "runtime I/O: the clock read-back returns a real host timestamp" {
    const gpa = std.testing.allocator;
    var io_instance: Io.Threaded = .init(gpa, .{});
    defer io_instance.deinit();
    const io = io_instance.io();
    var root = try std.Io.Dir.openDirAbsolute(io, @import("build_options").zig_std_dir, .{});
    defer root.close(io);
    var native: NativeModuleSource = .{ .io = io, .root = root };

    var pool = try InternPool.init(gpa);
    defer pool.deinit();
    const ns = try pool.createNamespace(gpa, .{});
    var session = Session.init(gpa, &pool, ns);
    defer session.deinit();
    session.module_source = &native.interface;
    session.runtime.io = io;

    var diag: Io.Writer.Allocating = .init(gpa);
    defer diag.deinit();

    _ = try eval.run(&session, "const io = @import(\"root\").std_options_debug_io;", &diag.writer);
    try expectRendersTrue(gpa, &session, "@import(\"std\").Io.Clock.now(.real, io).nanoseconds > 1600000000000000000");
    try expectRendersTrue(gpa, &session, "blk: { const std = @import(\"std\"); const a = std.Io.Clock.now(.awake, io); const b = std.Io.Clock.now(.awake, io); break :blk b.nanoseconds >= a.nanoseconds; }");
}

// The filesystem read: `openFile`/`readStreaming` reach `__repl_open`/`__repl_read`, opening the host file
// and storing its bytes into the interpreter buffer. Reads `build.zig.zon` from the test cwd, and checks a
// missing file surfaces the error.
test "runtime I/O: openFile + read materializes host bytes into the interpreter buffer" {
    const gpa = std.testing.allocator;
    var io_instance: Io.Threaded = .init(gpa, .{});
    defer io_instance.deinit();
    const io = io_instance.io();
    var root = try std.Io.Dir.openDirAbsolute(io, @import("build_options").zig_std_dir, .{});
    defer root.close(io);
    var native: NativeModuleSource = .{ .io = io, .root = root };

    var pool = try InternPool.init(gpa);
    defer pool.deinit();
    const ns = try pool.createNamespace(gpa, .{});
    var session = Session.init(gpa, &pool, ns);
    defer session.deinit();
    session.module_source = &native.interface;
    session.runtime.io = io;

    var diag: Io.Writer.Allocating = .init(gpa);
    defer diag.deinit();

    _ = try eval.run(&session, "const std = @import(\"std\"); const io = @import(\"root\").std_options_debug_io;", &diag.writer);
    try expectRendersTrue(gpa, &session, "blk: { var buf: [8]u8 = undefined; const f = std.Io.Dir.cwd().openFile(io, \"build.zig.zon\", .{}) catch break :blk false; const n = f.readStreaming(io, &.{buf[0..]}) catch break :blk false; break :blk n > 0 and buf[0] == '.'; }");
    try expectRendersTrue(gpa, &session, "if (std.Io.Dir.cwd().openFile(io, \"no-such-file-zzz\", .{})) |_| false else |_| true");
}

// `File.close` frees the descriptor and reuses the slot, so repeated open/close keeps every read working
// and the handle table stays bounded; the case asserts its size directly.
test "runtime I/O: close frees the descriptor and the handle table stays bounded" {
    const gpa = std.testing.allocator;
    var io_instance: Io.Threaded = .init(gpa, .{});
    defer io_instance.deinit();
    const io = io_instance.io();
    var root = try std.Io.Dir.openDirAbsolute(io, @import("build_options").zig_std_dir, .{});
    defer root.close(io);
    var native: NativeModuleSource = .{ .io = io, .root = root };

    var pool = try InternPool.init(gpa);
    defer pool.deinit();
    const ns = try pool.createNamespace(gpa, .{});
    var session = Session.init(gpa, &pool, ns);
    defer session.deinit();
    session.module_source = &native.interface;
    session.runtime.io = io;

    var diag: Io.Writer.Allocating = .init(gpa);
    defer diag.deinit();

    _ = try eval.run(&session, "const std = @import(\"std\"); const io = @import(\"root\").std_options_debug_io;", &diag.writer);
    try expectRendersTrue(gpa, &session,
        \\blk: {
        \\    var i: usize = 0;
        \\    while (i < 5) : (i += 1) {
        \\        var buf: [1]u8 = undefined;
        \\        const f = std.Io.Dir.cwd().openFile(io, "build.zig.zon", .{}) catch break :blk false;
        \\        const n = f.readStreaming(io, &.{buf[0..]}) catch break :blk false;
        \\        if (n == 0) break :blk false;
        \\        f.close(io);
        \\    }
        \\    break :blk true;
        \\}
    );
    try std.testing.expectEqual(@as(usize, 1), session.runtime.open_files.items.len);
}

test "runtime allocator: alloc, free, and typed by-ref iteration round-trip through the intrinsic heap" {
    const gpa = std.testing.allocator;
    var io_instance: Io.Threaded = .init(gpa, .{});
    defer io_instance.deinit();
    const io = io_instance.io();
    var root = try std.Io.Dir.openDirAbsolute(io, @import("build_options").zig_std_dir, .{});
    defer root.close(io);
    var native: NativeModuleSource = .{ .io = io, .root = root };

    var pool = try InternPool.init(gpa);
    defer pool.deinit();
    const ns = try pool.createNamespace(gpa, .{});
    var session = Session.init(gpa, &pool, ns);
    defer session.deinit();
    session.module_source = &native.interface;
    session.runtime.io = io;

    var diag: Io.Writer.Allocating = .init(gpa);
    defer diag.deinit();

    _ = try eval.run(&session, "const std = @import(\"std\"); const gpa = @import(\"root\").std_options_allocator;", &diag.writer);
    try expectRendersTrue(gpa, &session, "blk: { const s = try gpa.alloc(u8, 8); defer gpa.free(s); s[0] = 42; s[7] = 9; break :blk @as(u32, s[0]) + s[7] == 51; }");
    try expectRendersTrue(gpa, &session, "blk: { const s = try gpa.alloc(u32, 4); defer gpa.free(s); for (s, 0..) |*e, i| e.* = @intCast(i * 10); break :blk s[3] == 30; }");
}

fn expectShimRenders(gpa: std.mem.Allocator, source: []const u8, expected: []const u8) !void {
    var io_instance: Io.Threaded = .init(gpa, .{});
    defer io_instance.deinit();
    const io = io_instance.io();

    var tmp = std.testing.tmpDir(.{});
    defer tmp.cleanup();
    try tmp.dir.writeFile(io, .{ .sub_path = "prog.zig", .data = source });

    var std_root = try std.Io.Dir.openDirAbsolute(io, @import("build_options").zig_std_dir, .{});
    defer std_root.close(io);
    var prog_src: NativeModuleSource = .{ .io = io, .root = tmp.dir };
    var std_src: NativeModuleSource = .{ .io = io, .root = std_root };
    var layered = LayeredModuleSource.init(&prog_src.interface, &std_src.interface);

    var pool = try InternPool.init(gpa);
    defer pool.deinit();
    const ns = try pool.createNamespace(gpa, .{});
    var session = Session.init(gpa, &pool, ns);
    defer session.deinit();
    session.module_source = &layered.interface;
    session.runtime.io = io;

    const shim = try InputShape.startMain(gpa, "prog.zig");
    defer gpa.free(shim);

    var diag: Io.Writer.Allocating = .init(gpa);
    defer diag.deinit();
    const value = (try eval.run(&session, shim, &diag.writer)).value.?;
    var buf: [16]u8 = undefined;
    var w = Io.Writer.fixed(&buf);
    try render.render(value, session.intern_pool, &session, &w);
    try std.testing.expectEqualStrings(expected, w.buffered());
}

test "runtime start: the callMain shim dispatches on main's signature" {
    const gpa = std.testing.allocator;
    try expectShimRenders(gpa, "const std = @import(\"std\");\npub fn main(init: std.process.Init) u8 { _ = init; return 7; }", "7");
    try expectShimRenders(gpa, "pub fn main() u8 { return 3; }", "3");
    try expectShimRenders(gpa, "const std = @import(\"std\");\npub fn main(m: std.process.Init.Minimal) u8 { _ = m; return 4; }", "4");
    try expectShimRenders(gpa, "pub fn main() !u8 { return 5; }", "5");
}

// Exercises the error-union switch payload binding and the positional file write.
test "runtime start: a File.Writer over a local buffer drains to the sink" {
    const gpa = std.testing.allocator;
    var io_instance: Io.Threaded = .init(gpa, .{});
    defer io_instance.deinit();
    const host_io = io_instance.io();
    var std_root = try std.Io.Dir.openDirAbsolute(host_io, @import("build_options").zig_std_dir, .{});
    defer std_root.close(host_io);
    var native: NativeModuleSource = .{ .io = host_io, .root = std_root };

    var sink: Io.Writer.Allocating = .init(gpa);
    defer sink.deinit();
    var writer_io: WriterIo = .{ .writer = &sink.writer };

    var pool = try InternPool.init(gpa);
    defer pool.deinit();
    const ns = try pool.createNamespace(gpa, .{});
    var session = Session.init(gpa, &pool, ns);
    defer session.deinit();
    session.module_source = &native.interface;
    session.runtime.io = writer_io.io();

    var diag: Io.Writer.Allocating = .init(gpa);
    defer diag.deinit();
    _ = try eval.run(&session, "const std = @import(\"std\"); const io = @import(\"root\").std_options_debug_io;", &diag.writer);
    _ = try eval.run(&session, "blk: { var buf: [64]u8 = undefined; var fw = std.Io.File.stdout().writer(io, &buf); try fw.interface.writeAll(\"drained!\"); try fw.interface.flush(); break :blk @as(u8, 0); }", &diag.writer);
    try std.testing.expectEqualStrings("drained!", sink.written());
}

fn expectRendersTrue(gpa: std.mem.Allocator, session: *Session, src: []const u8) !void {
    var diag: Io.Writer.Allocating = .init(gpa);
    defer diag.deinit();
    const value = (try eval.run(session, src, &diag.writer)).value.?;
    var buf: [16]u8 = undefined;
    var w = Io.Writer.fixed(&buf);
    try render.render(value, session.intern_pool, session, &w);
    try std.testing.expectEqualStrings("true", w.buffered());
}

// Pull every co-located compliance suite into the build so `zig build test`
// discovers them; each file drives `check`/`expectDiagnostic` from this module.
test {
    _ = @import("adversarial_test.zig");
    _ = @import("aggregate_test.zig");
    _ = @import("arith_test.zig");
    _ = @import("array_ops_test.zig");
    _ = @import("async_test.zig");
    _ = @import("builtin_test.zig");
    _ = @import("cast_test.zig");
    _ = @import("coercion_test.zig");
    _ = @import("comptime_scope_test.zig");
    _ = @import("control_flow_test.zig");
    _ = @import("diagnostics_test.zig");
    _ = @import("enum_test.zig");
    _ = @import("error_test.zig");
    _ = @import("import_test.zig");
    _ = @import("fn_test.zig");
    _ = @import("memory_test.zig");
    _ = @import("module_test.zig");
    _ = @import("optional_test.zig");
    _ = @import("pointer_test.zig");
    _ = @import("reflect_test.zig");
    _ = @import("repl_test.zig");
    _ = @import("sad_paths_test.zig");
    _ = @import("slice_test.zig");
    _ = @import("string_render_test.zig");
    _ = @import("struct_test.zig");
    _ = @import("switch_test.zig");
    _ = @import("typeof_test.zig");
    _ = @import("union_test.zig");
    _ = @import("vector_test.zig");
}
