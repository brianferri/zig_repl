//! Records how a self-hosted backend lowers each function of the explorer's program, one view per
//! stage, each instruction tied to the one it came from:
//!
//! - AIR as the backend receives it: legalized for the target, with liveness marking each unused
//!   result `!`, nested as its bodies nest (see `Air.Print`). Each instruction carries the ZIR
//!   instruction analysis appended it for (see `Sema.AirOrigin`) and that instruction's source
//!   span (see `zir_source`).
//! - MIR, each instruction carrying the AIR instruction the backend generated it from (see
//!   `codegen.MirOriginHook`).
//! - Assembly, each instruction carrying the MIR instruction it was lowered from.
//!
//! Every MIR and assembly instruction also carries the span its AIR instruction has, so a view
//! colors each instruction by the source it came from.
//!
//! The AIR capture hook hands over each function's AIR as analysis finishes it, when the sources of
//! its instructions are known (see `capture`). The backend's own codegen task then legalizes it,
//! analyzes its liveness and generates its MIR, and the codegen capture hook hands over what that
//! task made (see `generated` and `Zcu.PerThread.runCodegenInner`).

const std = @import("std");
const compiler = @import("compiler");

const Air = compiler.Air;
const InternPool = compiler.InternPool;
const Sema = compiler.Sema;
const Zcu = compiler.Zcu;
const codegen = compiler.codegen;
const air_source = @import("front.zig").air_source;
const explore = @import("explore.zig");

pub const x86_64 = @import("lowering/x86_64.zig");

const Allocator = std.mem.Allocator;
const Writer = std.Io.Writer;
const assert = std.debug.assert;

pub const Span = air_source.Span;

const Source = air_source.Source;
const frames_max = air_source.frames_max;

pub const AirRow = struct {
    /// The instruction's index, null for a row that names a branch of the instruction above it.
    id: ?u32,
    /// How many bodies the row is nested in.
    depth: u32,
    /// The instruction's tag, null for a branch's name.
    tag: ?[]const u8,
    text: []const u8,
    /// Whether the instruction only tells the debugger something (see `debugOnly`).
    debug: bool,
    /// The index of the ZIR instruction the AIR instruction came from.
    zir: ?u32,
    span: ?Span,
};

pub const MirRow = struct {
    id: u32,
    /// The AIR instruction the MIR instruction was generated from, null for code the backend adds
    /// around the function's body, such as its prologue.
    air: ?u32,
    text: []const u8,
    /// Whether the instruction encodes to nothing: a marker for the debugger or a directive.
    debug: bool,
    span: ?Span,
};

pub const AssemblyRow = struct {
    /// The MIR instruction the instruction was lowered from, null for a label.
    mir: ?u32,
    /// The instruction's mnemonic, null for a label.
    mnemonic: ?[]const u8,
    text: []const u8,
    span: ?Span,
};

pub const Function = struct {
    name: []const u8,
    air: []AirRow,
    mir: []MirRow,
    assembly: []AssemblyRow,
};

/// The MIR and assembly rows of a function, from its backend.
pub const BackendRows = struct {
    mir: []MirRow,
    assembly: []AssemblyRow,
};

/// The functions of one compile's root file, in the order analysis reached them.
pub const Lowering = struct {
    arena: std.heap.ArenaAllocator,
    functions: std.ArrayList(Function),
    /// Each captured function's sources and its place in `functions`, recorded as analysis hands
    /// over its AIR (see `capture`), for when the backend generates it (see `generated`).
    captured: std.AutoHashMapUnmanaged(InternPool.Index, Captured),
    /// The captured functions the backend hasn't generated yet.
    pending: u32,
    /// Analysis captures on its thread while the backend generates functions on others, several at
    /// once (see `Zcu.CodegenTaskPool`), so each takes the lowering under this.
    mutex: std.Io.Mutex,

    const Captured = struct {
        sources: []?Source,
        function_index: u32,
    };

    pub fn init(gpa: Allocator) Lowering {
        return .{
            .arena = .init(gpa),
            .functions = .empty,
            .captured = .empty,
            .pending = 0,
            .mutex = .init,
        };
    }

    pub fn deinit(lowering: *Lowering) void {
        lowering.arena.deinit();
        lowering.* = undefined;
    }

    /// Writes `{"functions": [...]}`, each function with its three stages as arrays of rows. The
    /// compile finished, so the backend generated every function analysis handed over.
    pub fn writeJson(lowering: *const Lowering, w: *Writer) Writer.Error!void {
        assert(lowering.pending == 0);
        try std.json.Stringify.value(.{ .functions = lowering.functions.items }, .{}, w);
    }

    /// Moves every span from the compiled source to the snippet `view` maps it to, dropping a span
    /// outside the snippet.
    pub fn translate(lowering: *Lowering, view: explore.View) void {
        for (lowering.functions.items) |function| {
            for (function.air) |*row| row.span = translateSpan(view, row.span);
            for (function.mir) |*row| row.span = translateSpan(view, row.span);
            for (function.assembly) |*row| row.span = translateSpan(view, row.span);
        }
    }
};

fn translateSpan(view: explore.View, span: ?Span) ?Span {
    const found = span orelse return null;
    const moved = view.translate(.{ .start = found.lo, .end = found.hi }) orelse return null;
    return .{ .lo = moved.start, .hi = moved.end };
}

/// The lowering the hooks add to while the explorer compiles its program, and null otherwise.
pub var active: ?*Lowering = null;

/// The MIR-origin hook, which records into `active` (see `codegen.mir_origin_hook`).
pub const mir_origin_hook: codegen.MirOriginHook = .{
    .enter = mirEnter,
    .inst = mirInst,
    .leave = mirLeave,
};

/// Records the sources of `func_index`'s AIR into `active` when there is one and the function
/// belongs to the root file. Reads `air` and leaves it to the backend, which owns it.
pub fn capture(
    pt: Zcu.PerThread,
    func_index: InternPool.Index,
    air: Air,
    air_origins: []const Sema.AirOrigin,
) Allocator.Error!void {
    const lowering = active orelse return;
    const zcu = pt.zcu;
    const nav = zcu.funcInfo(func_index).owner_nav;
    const root_file = zcu.module_roots.get(zcu.main_mod).?.unwrap().?;
    if (zcu.navFileScopeIndex(nav) != root_file) return;

    lowering.mutex.lockUncancelable(zcu.comp.io);
    defer lowering.mutex.unlock(zcu.comp.io);
    const arena = lowering.arena.allocator();
    // ? Analysis appended these, and legalization appends its own after them (see `airRows`).
    const sources = try air_source.airSources(arena, zcu, root_file, func_index, air, air_origins);
    // ? The function takes its place now, so the functions stay in analysis order whichever the
    // backend finishes first.
    const ip = &zcu.intern_pool;
    try lowering.functions.ensureUnusedCapacity(arena, 1);
    try lowering.captured.ensureUnusedCapacity(arena, 1);
    const function_index: u32 = @intCast(lowering.functions.items.len);
    lowering.functions.appendAssumeCapacity(.{
        .name = try arena.dupe(u8, ip.getNav(nav).name.toSlice(ip)),
        .air = &.{},
        .mir = &.{},
        .assembly = &.{},
    });
    const entry = lowering.captured.getOrPutAssumeCapacity(func_index);
    // ? A codegen compile runs one update without incremental analysis, which analyzes each
    // function body once (see `codegen.compile`).
    assert(!entry.found_existing);
    entry.value_ptr.* = .{ .sources = sources, .function_index = function_index };
    lowering.pending += 1;
}

/// Records what the backend generated for `func_index` into `active`, when there is one and
/// `capture` recorded the function (see `Zcu.PerThread.codegen_capture_hook`). `air` is legalized.
pub fn generated(
    pt: Zcu.PerThread,
    func_index: InternPool.Index,
    air: *const Air,
    liveness: *const ?Air.Liveness,
    result: *const codegen.Error!codegen.AnyMir,
) Allocator.Error!void {
    const lowering = active orelse return;
    // ? The origin hook recorded this function's events on this thread, which generated it.
    defer mir_events.list.clearAndFree(lowering.arena.child_allocator);
    defer x86_64.clearMirTexts(lowering.arena.child_allocator);
    assert(mir_events.reserved == 0);
    const zcu = pt.zcu;
    const gpa = zcu.gpa;
    const nav = zcu.funcInfo(func_index).owner_nav;

    lowering.mutex.lockUncancelable(zcu.comp.io);
    defer lowering.mutex.unlock(zcu.comp.io);
    const captured = lowering.captured.get(func_index) orelse return;
    const function = &lowering.functions.items[captured.function_index];
    assert(function.air.len == 0);
    lowering.pending -= 1;
    const arena = lowering.arena.allocator();

    const air_spans = try arena.alloc(?Span, air.instructions.len);
    @memset(air_spans, null);
    function.air = try airRows(arena, gpa, zcu, air.*, liveness.*, captured.sources, air_spans);

    const any_mir = result.* catch |err| {
        const message: []const u8 = switch (err) {
            error.OutOfMemory => return error.OutOfMemory,
            error.Canceled => "the compilation was canceled",
            error.AlreadyReported => try codegenFailure(arena, zcu, nav),
        };
        const row: MirRow = .{
            .id = 0,
            .air = null,
            .text = message,
            .debug = false,
            .span = null,
        };
        function.mir = try arena.dupe(MirRow, &.{row});
        return;
    };

    // ? Each backend generates its own MIR (see `codegen.AnyMir.tag`), and the explorer lowers
    // for the backends listed here alone (see `wasm.replLower`).
    const target = &zcu.navFileScope(nav).mod.?.resolved_target.result;
    const events = mir_events.list.items;
    const backend_rows = switch (std.zig.compilerBackend(target, false)) {
        .stage2_x86_64 => try x86_64.rows(
            arena,
            gpa,
            pt,
            func_index,
            &any_mir.x86_64,
            events,
            air_spans,
        ),
        else => unreachable,
    };
    function.mir = backend_rows.mir;
    function.assembly = backend_rows.assembly;
}

/// The message the failed generation of `nav` stored (see `Zcu.codegenFailMsg`).
fn codegenFailure(
    arena: Allocator,
    zcu: *Zcu,
    nav: InternPool.Nav.Index,
) Allocator.Error![]const u8 {
    const comp = zcu.comp;
    comp.mutex.lockUncancelable(comp.io);
    defer comp.mutex.unlock(comp.io);
    const message = zcu.failed_codegen.get(nav) orelse return "the backend failed";
    return arena.dupe(u8, message.msg);
}

/// The AIR in body order, one row per instruction, with a row naming each branch of a
/// conditional or a switch. Fills `air_spans`, the span of every instruction: an instruction
/// legalization appended takes the span of the instruction it replaced, which holds it.
fn airRows(
    arena: Allocator,
    gpa: Allocator,
    zcu: *Zcu,
    air: Air,
    liveness: ?Air.Liveness,
    /// The source of each instruction analysis appended, which come before legalization's.
    analyzed_sources: []const ?Source,
    air_spans: []?Span,
) Allocator.Error![]AirRow {
    const Frame = struct {
        body: []const Air.Inst.Index,
        next: u32,
        depth: u32,
        /// The source of the instruction the body belongs to.
        source: ?Source,
        /// The branch the body is, named in a row ahead of it.
        label: ?[]const u8,
    };
    var stack: std.ArrayList(Frame) = .empty;
    defer stack.deinit(gpa);
    try stack.append(gpa, .{
        .body = air.getMainBody(),
        .next = 0,
        .depth = 0,
        .source = null,
        .label = null,
    });

    var text: Writer.Allocating = .init(gpa);
    defer text.deinit();
    var rows: std.ArrayList(AirRow) = .empty;
    const tags = air.instructions.items(.tag);
    while (stack.items.len > 0) {
        const frame = &stack.items[stack.items.len - 1];
        if (frame.label) |label| {
            frame.label = null;
            try rows.append(arena, .{
                .id = null,
                .depth = frame.depth - 1,
                .tag = null,
                .text = label,
                .debug = false,
                .zir = null,
                .span = null,
            });
            continue;
        }
        if (frame.next == frame.body.len) {
            _ = stack.pop();
            continue;
        }
        const inst = frame.body[frame.next];
        frame.next += 1;
        const depth = frame.depth;
        const index = @backingInt(inst);
        const analyzed = index < analyzed_sources.len;
        const source = if (analyzed) analyzed_sources[index] else frame.source;
        if (source) |found| air_spans[index] = found.span;

        text.clearRetainingCapacity();
        air.writeInst(&text.writer, inst, zcu, liveness);
        try rows.append(arena, .{
            .id = index,
            .depth = depth,
            .tag = @tagName(tags[index]),
            .text = try arena.dupe(u8, std.mem.trimStart(u8, text.written(), " ")),
            .debug = debugOnly(tags[index]),
            .zir = if (source) |found| found.zir else null,
            .span = if (source) |found| found.span else null,
        });

        // ? Bodies go on the stack last first, so the first one is walked next.
        const bodies = try instBodies(gpa, air, inst, tags[index]);
        defer gpa.free(bodies);
        var body_index = bodies.len;
        while (body_index > 0) {
            body_index -= 1;
            const body = bodies[body_index];
            try stack.append(gpa, .{
                .body = body.insts,
                .next = 0,
                .depth = depth + 1 + @intFromBool(body.label != null),
                .source = source,
                .label = body.label,
            });
        }
    }
    return rows.items;
}

/// Whether an AIR instruction only tells the debugger something: where a statement starts, a
/// variable or argument's name, or an empty statement it can stop on.
fn debugOnly(tag: Air.Inst.Tag) bool {
    return switch (tag) {
        .dbg_stmt, .dbg_empty_stmt, .dbg_var_ptr, .dbg_var_val, .dbg_arg_inline => true,
        else => false,
    };
}

/// A body of an AIR instruction, and the name of the branch it is, for an instruction with more
/// than one.
pub const Body = struct {
    label: ?[]const u8,
    insts: []const Air.Inst.Index,
};

/// The bodies of `inst`, in the order `Air.Print` prints them.
pub fn instBodies(
    gpa: Allocator,
    air: Air,
    inst: Air.Inst.Index,
    tag: Air.Inst.Tag,
) Allocator.Error![]Body {
    return switch (tag) {
        .block => gpa.dupe(Body, &.{.{ .label = null, .insts = air.unwrapBlock(inst).body }}),
        .loop => gpa.dupe(Body, &.{.{ .label = null, .insts = air.unwrapBlock(inst).body }}),
        .dbg_inline_block => gpa.dupe(Body, &.{.{
            .label = null,
            .insts = air.unwrapDbgBlock(inst).body,
        }}),
        .@"try", .try_cold => gpa.dupe(Body, &.{.{
            .label = null,
            .insts = air.unwrapTry(inst).else_body,
        }}),
        .try_ptr, .try_ptr_cold => gpa.dupe(Body, &.{.{
            .label = null,
            .insts = air.unwrapTryPtr(inst).else_body,
        }}),
        .cond_br => cond_br: {
            const cond_br = air.unwrapCondBr(inst);
            break :cond_br gpa.dupe(Body, &.{
                .{ .label = "then:", .insts = cond_br.then_body },
                .{ .label = "else:", .insts = cond_br.else_body },
            });
        },
        .switch_br, .loop_switch_br => switch_br: {
            const switch_br = air.unwrapSwitch(inst);
            var bodies: std.ArrayList(Body) = .empty;
            errdefer bodies.deinit(gpa);
            var cases = switch_br.iterateCases();
            while (cases.next()) |case| {
                try bodies.append(gpa, .{ .label = "case:", .insts = case.body });
            }
            const else_body = cases.elseBody();
            if (else_body.len != 0) {
                try bodies.append(gpa, .{ .label = "else:", .insts = else_body });
            }
            break :switch_br bodies.toOwnedSlice(gpa);
        },
        else => gpa.alloc(Body, 0),
    };
}

/// The origin hook's entries for the function being generated, in the shape of `Sema.AirOrigin`.
const MirEvents = struct {
    list: std.ArrayList(MirEvent) = .empty,
    /// The unused capacity reserved for the `leave` entries of the bodies being generated.
    reserved: u32 = 0,
};

pub const MirEvent = struct {
    mir_len: u32,
    event: union(enum) {
        enter,
        inst: Air.Inst.Index,
        leave,
    },
};

/// The origin hook's entries for the function this thread generates. The backend generates a
/// function on one thread from start to finish, and several functions at once on different threads
/// (see `Zcu.CodegenTaskPool`), so each thread records its own, and `generated`, which runs on the
/// same thread when the function is done, takes them.
threadlocal var mir_events: MirEvents = .{};

fn mirEnter(mir_len: u32) Allocator.Error!void {
    const lowering = active orelse return;
    const gpa = lowering.arena.child_allocator;
    try mir_events.list.ensureUnusedCapacity(gpa, mir_events.reserved + 2);
    mir_events.list.appendAssumeCapacity(.{ .mir_len = mir_len, .event = .enter });
    mir_events.reserved += 1;
}

fn mirInst(mir_len: u32, inst: Air.Inst.Index) Allocator.Error!void {
    const lowering = active orelse return;
    const gpa = lowering.arena.child_allocator;
    try mir_events.list.ensureUnusedCapacity(gpa, mir_events.reserved + 1);
    mir_events.list.appendAssumeCapacity(.{ .mir_len = mir_len, .event = .{ .inst = inst } });
}

fn mirLeave(mir_len: u32) void {
    if (active == null) return;
    assert(mir_events.reserved > 0);
    mir_events.reserved -= 1;
    mir_events.list.appendAssumeCapacity(.{ .mir_len = mir_len, .event = .leave });
}

/// The AIR instruction each of the `mir_len` MIR instructions came from, from the origin hook's
/// `events`: the innermost body's current instruction when the MIR instruction was appended.
pub fn mirAirs(
    arena: Allocator,
    events: []const MirEvent,
    mir_len: usize,
) Allocator.Error![]?u32 {
    const airs = try arena.alloc(?u32, mir_len);
    @memset(airs, null);
    var frames: [frames_max]?u32 = undefined;
    var frames_len: u32 = 0;
    var frames_untracked: u32 = 0;
    for (events, 0..) |entry, entry_index| {
        switch (entry.event) {
            .enter => if (frames_len == frames_max) {
                frames_untracked += 1;
            } else {
                frames[frames_len] = if (frames_len > 0) frames[frames_len - 1] else null;
                frames_len += 1;
            },
            .inst => |inst| if (frames_untracked == 0) {
                assert(frames_len > 0);
                frames[frames_len - 1] = @backingInt(inst);
            },
            .leave => if (frames_untracked > 0) {
                frames_untracked -= 1;
            } else {
                assert(frames_len > 0);
                frames_len -= 1;
            },
        }
        const end = if (entry_index + 1 < events.len) events[entry_index + 1].mir_len else mir_len;
        const air: ?u32 = if (frames_len > 0) frames[frames_len - 1] else null;
        for (airs[entry.mir_len..@min(end, mir_len)]) |*slot| slot.* = air;
    }
    return airs;
}
