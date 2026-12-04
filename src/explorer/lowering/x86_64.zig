//! The MIR and assembly rows of a function the x86_64 backend generated.
//!
//! - MIR prints as the backend's own debug printer shows it (see `CodeGen.formatWipMir`): each
//!   instruction as what it lowers to, each pseudo-instruction by name and data.
//! - Assembly is what `Lower` produces from each MIR instruction, in the order Emit encodes it,
//!   with a label (`.L12:`) before each jump target and the symbol each relocation refers to. Emit
//!   encodes a symbol reference in the form its relocation needs, which can differ from the line
//!   shown here.

const std = @import("std");
const compiler = @import("compiler");
const lowering = @import("../lowering.zig");

const InternPool = compiler.InternPool;
const backend = compiler.backends.x86_64;
const CodeGen = backend.CodeGen;
const Lower = backend.Lower;
const Mir = backend.Mir;
const Type = compiler.Type;
const Zcu = compiler.Zcu;
const encoder = backend.encoder;

const Allocator = std.mem.Allocator;
const Writer = std.Io.Writer;
const MirRow = lowering.MirRow;
const AssemblyRow = lowering.AssemblyRow;
const Span = lowering.Span;

pub fn rows(
    arena: Allocator,
    gpa: Allocator,
    pt: Zcu.PerThread,
    func_index: InternPool.Index,
    mir: *const Mir,
    events: []const lowering.MirEvent,
    air_spans: []const ?Span,
) Allocator.Error!lowering.BackendRows {
    const zcu = pt.zcu;
    const func = zcu.funcInfo(func_index);
    const nav = func.owner_nav;
    const fn_info = zcu.typeToFunc(.fromInterned(func.ty)).?;
    // ? Emit builds its `Lower` the same way (see `Mir.emit`).
    var lower: Lower = .{
        .target = &zcu.navFileScope(nav).mod.?.resolved_target.result,
        .allocator = gpa,
        .mir = mir.*,
        .cc = fn_info.cc,
        .src_loc = zcu.navSrcLoc(nav),
    };
    const airs = try lowering.mirAirs(arena, events, mir.instructions.len);
    return .{
        .mir = try mirRows(arena, gpa, &lower, airs, air_spans),
        .assembly = try assemblyRows(arena, gpa, zcu, &lower, airs, air_spans),
    };
}

/// The span of MIR instruction `index`: its AIR instruction's.
fn mirSpan(airs: []const ?u32, air_spans: []const ?Span, index: usize) ?Span {
    const air = airs[index] orelse return null;
    return air_spans[air];
}

fn mirRows(
    arena: Allocator,
    gpa: Allocator,
    lower: *Lower,
    airs: []const ?u32,
    air_spans: []const ?Span,
) Allocator.Error![]MirRow {
    var text: Writer.Allocating = .init(gpa);
    defer text.deinit();
    var result: std.ArrayList(MirRow) = .empty;
    for (0..lower.mir.instructions.len) |mir_i| {
        const index: Mir.Inst.Index = @intCast(mir_i);
        // ? The backend's printer skips a removed instruction (see `CodeGen.addInst`).
        if (lower.mir.instructions.items(.ops)[mir_i] == .pseudo_dead_none) continue;
        const row: MirRow = .{
            .id = index,
            .air = airs[mir_i],
            .text = "",
            .debug = false,
            .span = mirSpan(airs, air_spans, mir_i),
        };

        const lowered = lower.lowerMir(index) catch |err| {
            const message = try lowerFailureMessage(arena, lower, err);
            try appendMirRows(arena, &result, row, false, message);
            continue;
        };
        text.clearRetainingCapacity();
        // ? An instruction that lowers to nothing prints by name and data, as the backend's
        // printer wrote it when it was added; its leading `  | ` marks a log line.
        if (lowered.insts.len == 0) {
            const printed = std.mem.trimStart(u8, mir_texts.text(index), " |");
            text.writer.writeAll(printed) catch return error.OutOfMemory;
        }
        for (lowered.insts, 0..) |lowered_inst, lowered_index| {
            if (lowered_index > 0) text.writer.writeByte('\n') catch return error.OutOfMemory;
            text.writer.print("{f}", .{lowered_inst}) catch return error.OutOfMemory;
        }
        // ? An instruction that lowers only to directives, or to no instruction at all, encodes
        // nothing, as a marker for the debugger does.
        const debug = for (lowered.insts) |lowered_inst| {
            if (lowered_inst.prefix != .directive) break false;
        } else true;
        try appendMirRows(arena, &result, row, debug, text.written());
    }
    return result.items;
}

/// Appends a copy of `row` for each line of `text`, with its line as its text and `debug` as its
/// debug flag.
fn appendMirRows(
    arena: Allocator,
    result: *std.ArrayList(MirRow),
    row: MirRow,
    debug: bool,
    text: []const u8,
) Allocator.Error!void {
    var lines = std.mem.splitScalar(u8, text, '\n');
    while (lines.next()) |line| {
        var line_row = row;
        line_row.text = try arena.dupe(u8, line);
        line_row.debug = debug;
        try result.append(arena, line_row);
    }
}

/// The message of the failure that stopped `Lower` on an instruction. A `LowerFail` message is
/// copied out, and `Lower`'s own copy freed.
fn lowerFailureMessage(
    arena: Allocator,
    lower: *Lower,
    err: Lower.Error,
) Allocator.Error![]const u8 {
    return switch (err) {
        error.OutOfMemory => error.OutOfMemory,
        error.LowerFail => message: {
            defer {
                lower.err_msg.?.deinit(lower.allocator);
                lower.err_msg = null;
            }
            break :message try arena.dupe(u8, lower.err_msg.?.msg);
        },
        else => @errorName(err),
    };
}

/// The text of each MIR instruction of the function this thread generates, as the backend's
/// printer writes it when the instruction is added (see `CodeGen.fmtWipMir`). The backend
/// generates a function on one thread from start to finish, so each thread records its own, and
/// `lowering.generated`, which runs on the same thread when the function is done, takes them.
const MirTexts = struct {
    bytes: std.ArrayList(u8) = .empty,
    /// Where each instruction's text ends in `bytes`.
    ends: std.ArrayList(u32) = .empty,

    fn text(texts: *const MirTexts, inst: Mir.Inst.Index) []const u8 {
        const start = if (inst == 0) 0 else texts.ends.items[inst - 1];
        return texts.bytes.items[start..texts.ends.items[inst]];
    }
};

threadlocal var mir_texts: MirTexts = .{};

/// Records the text of MIR instruction `inst` while the explorer lowers (see
/// `CodeGen.add_inst_hook`). A lazy symbol's code doesn't reach `lowering.generated`, so it isn't
/// recorded.
pub fn addedInst(cg: *CodeGen, inst: Mir.Inst.Index) Allocator.Error!void {
    const active = lowering.active orelse return;
    if (cg.owner == .lazy_sym) return;
    std.debug.assert(inst == mir_texts.ends.items.len);
    const gpa = active.arena.child_allocator;
    var writer: Writer.Allocating = .fromArrayList(gpa, &mir_texts.bytes);
    defer mir_texts.bytes = writer.toArrayList();
    // ? The writer fails only when it is out of memory.
    writer.writer.print("{f}", .{CodeGen.public.fmtWipMir(cg, inst)}) catch {
        return error.OutOfMemory;
    };
    try mir_texts.ends.append(gpa, @intCast(writer.writer.end));
}

/// Frees the texts recorded for the function this thread generated.
pub fn clearMirTexts(gpa: Allocator) void {
    mir_texts.bytes.clearAndFree(gpa);
    mir_texts.ends.clearAndFree(gpa);
}

fn assemblyRows(
    arena: Allocator,
    gpa: Allocator,
    zcu: *Zcu,
    lower: *Lower,
    airs: []const ?u32,
    air_spans: []const ?Span,
) Allocator.Error![]AssemblyRow {
    const instructions_len = lower.mir.instructions.len;
    var targets: std.DynamicBitSetUnmanaged = try .initEmpty(gpa, instructions_len);
    defer targets.deinit(gpa);
    var result: std.ArrayList(AssemblyRow) = .empty;
    for (0..instructions_len) |mir_i| {
        const lowered = lower.lowerMir(@intCast(mir_i)) catch |err| {
            return lowerFailure(arena, lower, err, result);
        };
        for (lowered.relocs) |reloc| switch (reloc.target) {
            .inst => |target| targets.set(target),
            .table, .nav, .uav, .lazy_sym, .extern_func => {},
        };
    }

    var text: Writer.Allocating = .init(gpa);
    defer text.deinit();
    for (0..instructions_len) |mir_i| {
        const index: Mir.Inst.Index = @intCast(mir_i);
        if (targets.isSet(index)) {
            const label = try std.fmt.allocPrint(arena, ".L{d}:", .{index});
            const row: AssemblyRow = .{
                .mir = null,
                .mnemonic = null,
                .text = label,
                .span = null,
            };
            try result.append(arena, row);
        }

        const lowered = lower.lowerMir(index) catch |err| {
            return lowerFailure(arena, lower, err, result);
        };
        for (lowered.insts, 0..) |lowered_inst, lowered_index| {
            if (lowered_inst.prefix == .directive) continue;
            text.clearRetainingCapacity();
            // ? The text writer fails only when it is out of memory.
            formatInstruction(
                lowered_inst,
                lowered.relocs,
                lowered_index,
                lower,
                zcu,
                &text.writer,
            ) catch {
                return error.OutOfMemory;
            };
            try result.append(arena, .{
                .mir = index,
                .mnemonic = @tagName(lowered_inst.encoding.mnemonic),
                .text = try arena.dupe(u8, text.written()),
                .span = mirSpan(airs, air_spans, mir_i),
            });
        }
    }
    return result.items;
}

/// Ends the assembly at an instruction `Lower` failed on, with the reason as its last row.
fn lowerFailure(
    arena: Allocator,
    lower: *Lower,
    err: Lower.Error,
    rows_before: std.ArrayList(AssemblyRow),
) Allocator.Error![]AssemblyRow {
    const message = try lowerFailureMessage(arena, lower, err);
    var result = rows_before;
    try result.append(arena, .{ .mir = null, .mnemonic = null, .text = message, .span = null });
    return result.items;
}

/// Writes lowered instruction `lowered_index` as `encoder.Instruction.format` writes it, with each
/// operand a relocation fills written as the relocation's target.
fn formatInstruction(
    lowered_inst: encoder.Instruction,
    relocs: []const Lower.Reloc,
    lowered_index: usize,
    lower: *const Lower,
    zcu: *Zcu,
    w: *Writer,
) Writer.Error!void {
    switch (lowered_inst.prefix) {
        .none, .directive => {},
        else => try w.print("{t} ", .{lowered_inst.prefix}),
    }
    try w.print("{t}", .{lowered_inst.encoding.mnemonic});
    for (lowered_inst.ops, lowered_inst.encoding.data.ops, 0..) |op, enc, op_index| {
        if (op == .none) break;
        if (op_index > 0) try w.writeByte(',');
        try w.writeByte(' ');
        const filled = for (relocs) |reloc| {
            if (reloc.lowered_inst_index != lowered_index) continue;
            if (reloc.op_index == op_index) break reloc;
        } else null;
        const reloc = filled orelse {
            try w.print("{f}", .{op.fmt(enc)});
            continue;
        };
        if (op == .mem) try w.writeByte('[');
        try formatTarget(reloc, lower, zcu, w);
        if (op == .mem) try w.writeByte(']');
    }
}

fn formatTarget(reloc: Lower.Reloc, lower: *const Lower, zcu: *Zcu, w: *Writer) Writer.Error!void {
    const ip = &zcu.intern_pool;
    switch (reloc.target) {
        .inst => |target| try w.print(".L{d}", .{target}),
        .table => try w.writeAll(".Ltable"),
        .nav => |nav| try w.print("{f}", .{ip.getNav(nav).fqn.fmt(ip)}),
        .uav => |uav| try w.print("__anon_{d}", .{@backingInt(uav.val)}),
        .lazy_sym => |lazy_sym| try w.print("{t} of {f}", .{
            lazy_sym.kind,
            Type.fromInterned(lazy_sym.ty).fmt(zcu),
        }),
        .extern_func => |name| try w.writeAll(name.toSlice(&lower.mir) orelse "extern"),
    }
    if (reloc.off > 0) try w.print("+{d}", .{reloc.off});
    if (reloc.off < 0) try w.print("{d}", .{reloc.off});
}
