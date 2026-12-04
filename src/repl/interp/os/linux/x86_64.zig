//! The x86_64 Linux system call instruction, as std issues it (see `std.os.linux.x86_64`):
//! `syscall` takes the call's number in rax and its arguments in rdi, rsi, rdx, r10, r8 and r9, and
//! returns its result in rax.

const std = @import("std");
const os = @import("../../os.zig");
const linux = @import("../linux.zig");

/// The constraints binding a system call's arguments, in argument order.
const argument_constraints = [_][]const u8{ "{rdi}", "{rsi}", "{rdx}", "{r10}", "{r8}", "{r9}" };

/// The constraint binding the call's number.
const number_constraint = "{rax}";

/// The constraint binding the call's result.
const result_constraint = "={rax}";

/// Runs `source` when it is the system call instruction, with its operands bound as std binds them,
/// and returns the call's result (see `linux.syscall`). Any other assembly stops the run.
pub fn assembly(
    context: os.Context,
    source: []const u8,
    outputs: []const []const u8,
    inputs: []const os.Operand,
) os.Error!u64 {
    if (!std.mem.eql(u8, std.mem.trim(u8, source, " \t\r\n"), "syscall")) {
        return os.stopAssembly(context, source);
    }
    for (outputs) |constraint| {
        if (std.mem.eql(u8, constraint, result_constraint)) continue;
        return os.stopAssembly(context, source);
    }

    var number: ?u64 = null;
    var arguments: [6]u64 = @splat(0);
    inputs: for (inputs) |input| {
        if (std.mem.eql(u8, input.constraint, number_constraint)) {
            number = input.value;
            continue;
        }
        for (argument_constraints, &arguments) |constraint, *argument| {
            if (!std.mem.eql(u8, input.constraint, constraint)) continue;
            argument.* = input.value;
            continue :inputs;
        }
        return os.stopAssembly(context, source);
    }

    const call_number = number orelse return os.stopAssembly(context, source);
    return linux.syscall(context, call_number, arguments);
}
