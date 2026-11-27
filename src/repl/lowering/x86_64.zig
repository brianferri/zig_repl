//! The MIR and assembly rows of a function the x86_64 backend generated.
//!
//! - MIR prints as the backend's own debug printer shows it (see `formatMir`): each instruction
//!   as what it lowers to, each pseudo-instruction by name and data.
//! - Assembly is what `Lower` produces from each MIR instruction, in the order Emit encodes it,
//!   with a label (`.L12:`) before each jump target and the symbol each relocation refers to. Emit
//!   encodes a symbol reference in the form its relocation needs, which can differ from the line
//!   shown here.

const std = @import("std");
const compiler = @import("compiler");
const lowering = @import("../lowering.zig");

const InternPool = compiler.InternPool;
const Lower = compiler.Lower;
const Mir = compiler.Mir;
const Type = compiler.Type;
const Value = compiler.Value;
const Zcu = compiler.Zcu;
const encoder = compiler.encoder;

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
        .mir = try mirRows(arena, gpa, zcu, &lower, airs, air_spans),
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
    zcu: *Zcu,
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
        const debug = encodesNothing(lower, index);
        text.clearRetainingCapacity();
        formatMir(lower, zcu, index, &text.writer) catch return error.OutOfMemory;
        var printed = std.mem.splitScalar(u8, text.written(), '\n');
        while (printed.next()) |piece| {
            try result.append(arena, .{
                .id = index,
                .air = airs[mir_i],
                .text = try arena.dupe(u8, piece),
                .debug = debug,
                .span = mirSpan(airs, air_spans, mir_i),
            });
        }
    }
    return result.items;
}

/// Whether MIR instruction `index` encodes to nothing: it lowers only to directives, or to no
/// instruction at all, as a marker for the debugger does.
fn encodesNothing(lower: *Lower, index: Mir.Inst.Index) bool {
    const lowered = lower.lowerMir(index) catch |err| {
        if (err == error.LowerFail) {
            lower.err_msg.?.deinit(lower.allocator);
            lower.err_msg = null;
        }
        return false;
    };
    for (lowered.insts) |inst| if (inst.prefix != .directive) return false;
    return true;
}

/// Writes MIR instruction `inst` the way the backend's debug printer does (see x86_64
/// `CodeGen.formatWipMir`), which prints the in-progress MIR as the backend generates it, one
/// line per instruction it lowers to. That printer marks each line as a continuation of its log
/// line (`  | `), which a row leaves out. Each instruction here comes from finished MIR, which
/// may hold pseudo-instructions that printer never sees, so those print by name alone.
fn formatMir(lower: *Lower, zcu: *Zcu, inst: Mir.Inst.Index, w: *Writer) Writer.Error!void {
    var first = true;
    for ((lower.lowerMir(inst) catch |err| switch (err) {
        error.LowerFail => {
            defer {
                lower.err_msg.?.deinit(lower.allocator);
                lower.err_msg = null;
            }
            try w.writeAll(lower.err_msg.?.msg);
            return;
        },
        else => |e| {
            try w.writeAll(@errorName(e));
            return;
        },
    }).insts) |lowered_inst| {
        if (!first) try w.writeAll("\n");
        try w.print("{f}", .{lowered_inst});
        first = false;
    }
    if (first) {
        const ip = &zcu.intern_pool;
        const mir_inst = lower.mir.instructions.get(inst);
        try w.print(".{s}", .{@tagName(mir_inst.ops)});
        switch (mir_inst.ops) {
            else => {},
            .pseudo_dbg_prologue_end_none,
            .pseudo_dbg_enter_block_none,
            .pseudo_dbg_leave_block_none,
            .pseudo_dbg_end_none,
            .pseudo_dbg_var_args_none,
            .pseudo_dead_none,
            => {},
            .pseudo_dbg_line_stmt_line_column,
            .pseudo_dbg_line_line_column,
            .pseudo_dbg_epilogue_begin_line_column,
            => try w.print(" {[line]d}, {[column]d}", mir_inst.data.line_column),
            .pseudo_dbg_enter_inline_func, .pseudo_dbg_leave_inline_func => try w.print(" {f}", .{
                ip.getNav(ip.indexToKey(mir_inst.data.ip_index).func.owner_nav).name.fmt(ip),
            }),
            .pseudo_dbg_arg_i_s, .pseudo_dbg_var_i_s => try w.print(" {d}", .{
                @as(i32, @bitCast(mir_inst.data.i.i)),
            }),
            .pseudo_dbg_arg_i_u, .pseudo_dbg_var_i_u => try w.print(" {d}", .{
                mir_inst.data.i.i,
            }),
            .pseudo_dbg_arg_i_64, .pseudo_dbg_var_i_64 => try w.print(" {d}", .{
                mir_inst.data.i64,
            }),
            .pseudo_dbg_arg_ro, .pseudo_dbg_var_ro => {
                const mem_op: encoder.Instruction.Operand = .{ .mem = .initSib(.qword, .{
                    .base = .{ .reg = mir_inst.data.ro.reg },
                    .disp = mir_inst.data.ro.off,
                }) };
                try w.print(" {f}", .{mem_op.fmt(.m)});
            },
            .pseudo_dbg_arg_fa, .pseudo_dbg_var_fa => {
                const mem_op: encoder.Instruction.Operand = .{ .mem = .initSib(.qword, .{
                    .base = .{ .frame = mir_inst.data.fa.index },
                    .disp = mir_inst.data.fa.off,
                }) };
                try w.print(" {f}", .{mem_op.fmt(.m)});
            },
            .pseudo_dbg_arg_m, .pseudo_dbg_var_m => {
                const mem_op: encoder.Instruction.Operand = .{
                    .mem = lower.mir.extraData(Mir.Memory, mir_inst.data.x.payload).data.decode(),
                };
                try w.print(" {f}", .{mem_op.fmt(.m)});
            },
            .pseudo_dbg_arg_val, .pseudo_dbg_var_val => try w.print(" {f}", .{
                Value.fromInterned(mir_inst.data.ip_index).fmtValue(zcu),
            }),
        }
    }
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
            const row: AssemblyRow = .{ .mir = null, .mnemonic = null, .text = label, .span = null };
            try result.append(arena, row);
        }

        const lowered = lower.lowerMir(index) catch |err| {
            return lowerFailure(arena, lower, err, result);
        };
        for (lowered.insts, 0..) |lowered_inst, lowered_index| {
            if (lowered_inst.prefix == .directive) continue;
            text.clearRetainingCapacity();
            const w = &text.writer;
            formatInstruction(lowered_inst, lowered.relocs, lowered_index, lower, zcu, w) catch {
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
    const message: []const u8 = switch (err) {
        error.OutOfMemory => return error.OutOfMemory,
        error.LowerFail => message: {
            defer {
                lower.err_msg.?.deinit(lower.allocator);
                lower.err_msg = null;
            }
            break :message try arena.dupe(u8, lower.err_msg.?.msg);
        },
        else => @errorName(err),
    };
    var result = rows_before;
    try result.append(arena, .{ .mir = null, .mnemonic = null, .text = message, .span = null });
    return result.items;
}

/// Writes `inst` as `encoder.Instruction.format` does, with each operand a relocation fills
/// written as the relocation's target.
fn formatInstruction(
    inst: encoder.Instruction,
    relocs: []const Lower.Reloc,
    lowered_index: usize,
    lower: *const Lower,
    zcu: *Zcu,
    w: *Writer,
) Writer.Error!void {
    switch (inst.prefix) {
        .none, .directive => {},
        else => try w.print("{s} ", .{@tagName(inst.prefix)}),
    }
    try w.print("{s}", .{@tagName(inst.encoding.mnemonic)});
    for (inst.ops, inst.encoding.data.ops, 0..) |op, enc, op_index| {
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
