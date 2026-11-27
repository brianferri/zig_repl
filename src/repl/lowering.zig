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
//! The capture hook hands over each function's AIR just before the backend's own codegen task
//! takes it. The recording repeats that task's steps on a copy (see
//! `Zcu.PerThread.runCodegenInner`): legalize, analyze liveness, generate MIR. A self-hosted
//! backend runs on a separate thread (see `Zcu.Feature.separate_thread`), which means generating
//! MIR only reads analysis state, so the copy lowers exactly as the original does.

const std = @import("std");
const compiler = @import("compiler");

const Air = compiler.Air;
const InternPool = compiler.InternPool;
const Sema = compiler.Sema;
const Zcu = compiler.Zcu;
const codegen = compiler.codegen;
const zir_source = @import("front/zir_source.zig");
const explore = @import("explore.zig");

pub const x86_64 = @import("lowering/x86_64.zig");

const Allocator = std.mem.Allocator;
const Writer = std.Io.Writer;
const assert = std.debug.assert;

/// A byte range of the program's source.
pub const Span = struct {
    lo: u32,
    hi: u32,
};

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

    pub fn init(gpa: Allocator) Lowering {
        return .{ .arena = .init(gpa), .functions = .empty };
    }

    pub fn deinit(lowering: *Lowering) void {
        lowering.arena.deinit();
        lowering.* = undefined;
    }

    /// Writes `{"functions": [...]}`, each function with its three stages as arrays of rows.
    pub fn writeJson(lowering: *const Lowering, w: *Writer) Writer.Error!void {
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

/// The lowering the capture hook adds to while the explorer compiles its program, and null
/// otherwise. The compiler analyzes on one thread, so captures arrive one at a time.
pub var active: ?*Lowering = null;

/// The nested bodies an origin is followed through; bodies nested deeper share the deepest one's
/// origin.
const frames_max = 256;

/// Records `func_index` into `active` when there is one and the function belongs to the root file.
/// Reads `air` and leaves it to the backend, which owns it.
pub fn capture(
    pt: Zcu.PerThread,
    func_index: InternPool.Index,
    air: Air,
    air_origins: []const Sema.AirOrigin,
) Allocator.Error!void {
    const lowering = active orelse return;
    const zcu = pt.zcu;
    const gpa = zcu.gpa;
    const ip = &zcu.intern_pool;
    const nav = zcu.funcInfo(func_index).owner_nav;
    const root_file = zcu.module_roots.get(zcu.main_mod).?.unwrap().?;
    if (zcu.navFileScopeIndex(nav) != root_file) return;
    const arena = lowering.arena.allocator();

    // ? Analysis appended these, and legalization appends its own after them.
    const sources = try airSources(arena, zcu, root_file, func_index, air, air_origins);

    var copy: Air = .{
        .instructions = (try air.instructions.toMultiArrayList().clone(gpa)).slice(),
        .extra = .empty,
    };
    defer copy.deinit(gpa);
    copy.extra = try air.extra.clone(gpa);
    if (codegen.legalizeFeatures(pt, nav)) |features| try copy.legalize(pt, features);
    var liveness: ?Air.Liveness = null;
    defer if (liveness) |*analyzed| analyzed.deinit(gpa);
    if (codegen.wantsLiveness(pt, nav)) liveness = try Air.Liveness.analyze(zcu, copy, ip);

    const air_spans = try arena.alloc(?Span, copy.instructions.len);
    @memset(air_spans, null);
    var function: Function = .{
        .name = try arena.dupe(u8, ip.getNav(nav).name.toSlice(ip)),
        .air = try airRows(arena, gpa, zcu, copy, liveness, sources, air_spans),
        .mir = &.{},
        .assembly = &.{},
    };

    var mir_events: MirEvents = .{};
    defer mir_events.list.deinit(gpa);
    mir_events_active = &mir_events;
    codegen.mir_origin_hook = .{ .enter = mirEnter, .inst = mirInst, .leave = mirLeave };
    const lf = zcu.comp.bin_file.?;
    const generated = codegen.generateFunction(lf, pt, func_index, &copy, &liveness);
    codegen.mir_origin_hook = null;
    mir_events_active = null;

    var any_mir = generated catch |err| {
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
        try lowering.functions.append(arena, function);
        return;
    };
    defer any_mir.deinit(zcu);

    const backend_rows = try x86_64.rows(
        arena,
        gpa,
        pt,
        func_index,
        &any_mir.x86_64,
        mir_events.list.items,
        air_spans,
    );
    function.mir = backend_rows.mir;
    function.assembly = backend_rows.assembly;
    try lowering.functions.append(arena, function);
}

/// Takes back the message a failed generation stored for `nav`, so the backend's own codegen task
/// stores and reports its failure (see `Zcu.codegenFailMsg`, which stores one message per nav).
fn codegenFailure(
    arena: Allocator,
    zcu: *Zcu,
    nav: InternPool.Nav.Index,
) Allocator.Error![]const u8 {
    const comp = zcu.comp;
    comp.mutex.lockUncancelable(comp.io);
    defer comp.mutex.unlock(comp.io);
    const entry = zcu.failed_codegen.fetchSwapRemove(nav) orelse return "the backend failed";
    defer entry.value.destroy(zcu.gpa);
    return arena.dupe(u8, entry.value.msg);
}

/// An instruction's source: its span and the ZIR instruction it came from.
const Source = struct {
    span: Span,
    zir: u32,
};

/// The source of each instruction analysis appended, from `air_origins`. An instruction takes the
/// innermost ZIR instruction with a position in the root file: one from another file, as in an
/// inlined call into the standard library, or without a position, takes the instruction its body
/// belongs to. An `arg` names its parameter directly.
fn airSources(
    arena: Allocator,
    zcu: *Zcu,
    root_file: Zcu.File.Index,
    func_index: InternPool.Index,
    air: Air,
    air_origins: []const Sema.AirOrigin,
) Allocator.Error![]?Source {
    const sources = try arena.alloc(?Source, air.instructions.len);
    @memset(sources, null);

    var frames: [frames_max]?Source = undefined;
    var frames_len: u32 = 0;
    var frames_untracked: u32 = 0;
    for (air_origins, 0..) |origin, origin_index| {
        switch (origin.event) {
            .enter => if (frames_len == frames_max) {
                frames_untracked += 1;
            } else {
                frames[frames_len] = null;
                frames_len += 1;
            },
            .inst => |at| if (frames_untracked == 0) {
                assert(frames_len > 0);
                frames[frames_len - 1] = zirSource(zcu, root_file, at.baseline, at.inst);
            },
            .leave => if (frames_untracked > 0) {
                frames_untracked -= 1;
            } else {
                assert(frames_len > 0);
                frames_len -= 1;
            },
        }
        const end = if (origin_index + 1 < air_origins.len)
            air_origins[origin_index + 1].air_len
        else
            air.instructions.len;
        const source = innermost(frames[0..frames_len]);
        for (sources[origin.air_len..end]) |*slot| slot.* = source;
    }

    const tags = air.instructions.items(.tag);
    const datas = air.instructions.items(.data);
    for (tags, datas, sources) |tag, data, *slot| {
        if (tag != .arg) continue;
        slot.* = paramSource(zcu, root_file, func_index, data.arg.zir_param_index);
    }
    return sources;
}

fn innermost(frames: []const ?Source) ?Source {
    var index = frames.len;
    while (index > 0) {
        index -= 1;
        if (frames[index]) |source| return source;
    }
    return null;
}

/// The source of instruction `inst`, whose offsets are relative to `baseline`, when it has a
/// position in the root file.
fn zirSource(
    zcu: *Zcu,
    root_file: Zcu.File.Index,
    baseline: Zcu.LazySrcLoc.Baseline,
    inst: std.zig.Zir.Inst.Index,
) ?Source {
    const file_index, const base = baseline.resolve(zcu) orelse return null;
    if (file_index != root_file) return null;
    const file = zcu.fileByIndex(file_index);
    const tree = file.getTree(zcu) catch return null;
    const zir = file.zir.?;
    const span = zir_source.span(zir, tree, base, inst) orelse return null;
    return .{ .span = .{ .lo = span.start, .hi = span.end }, .zir = @backingInt(inst) };
}

/// The source of parameter `param_index` of `func_index`, the `param` instruction of its
/// declaration (see `Zir.getFnInfo`).
fn paramSource(
    zcu: *Zcu,
    root_file: Zcu.File.Index,
    func_index: InternPool.Index,
    param_index: u32,
) ?Source {
    const ip = &zcu.intern_pool;
    const func = zcu.funcInfo(func_index);
    const body = func.zirBodyInstUnordered(ip).resolveFull(ip) orelse return null;
    if (body.file != root_file) return null;
    const zir = zcu.fileByIndex(body.file).zir.?;
    const fn_info = zir.getFnInfo(body.inst);
    if (param_index >= fn_info.param_body.len) return null;
    const nav = ip.getNav(func.owner_nav);
    const baseline: Zcu.LazySrcLoc.Baseline = .{ .inst = nav.analysis.?.zir_index, .node = .main };
    return zirSource(zcu, root_file, baseline, fn_info.param_body[param_index]);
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
const Body = struct {
    label: ?[]const u8,
    insts: []const Air.Inst.Index,
};

/// The bodies of `inst`, in the order `Air.Print` prints them.
fn instBodies(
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
    /// The unused capacity held for the `leave` entries of the bodies being generated.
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

/// The entries the origin hook appends to while `capture` generates MIR on this thread.
var mir_events_active: ?*MirEvents = null;

fn mirEnter(mir_len: u32) Allocator.Error!void {
    const events = mir_events_active.?;
    const gpa = active.?.arena.child_allocator;
    try events.list.ensureUnusedCapacity(gpa, events.reserved + 2);
    events.list.appendAssumeCapacity(.{ .mir_len = mir_len, .event = .enter });
    events.reserved += 1;
}

fn mirInst(mir_len: u32, inst: Air.Inst.Index) Allocator.Error!void {
    const events = mir_events_active.?;
    const gpa = active.?.arena.child_allocator;
    try events.list.ensureUnusedCapacity(gpa, events.reserved + 1);
    events.list.appendAssumeCapacity(.{ .mir_len = mir_len, .event = .{ .inst = inst } });
}

fn mirLeave(mir_len: u32) void {
    const events = mir_events_active.?;
    assert(events.reserved > 0);
    events.reserved -= 1;
    events.list.appendAssumeCapacity(.{ .mir_len = mir_len, .event = .leave });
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
