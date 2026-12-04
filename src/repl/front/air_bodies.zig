//! The bodies an AIR instruction nests, which a walk over a function's AIR descends into.

const std = @import("std");
const compiler = @import("compiler");

const Air = compiler.Air;
const Allocator = std.mem.Allocator;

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
