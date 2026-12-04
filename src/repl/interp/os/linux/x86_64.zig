//! The x86_64 Linux system call instruction, as std issues it (see `std.os.linux.x86_64`):
//! `syscall` takes the call's number in rax and its arguments in rdi, rsi, rdx, r10, r8 and r9, and
//! returns its result in rax.

const std = @import("std");
const os = @import("../../os.zig");
const linux = @import("../linux.zig");

/// The x86_64 system call numbers.
pub const Syscall = std.os.linux.syscalls.X64;

/// The constraints binding a system call's arguments, in argument order.
const argument_constraints = [_][]const u8{ "{rdi}", "{rsi}", "{rdx}", "{r10}", "{r8}", "{r9}" };

/// The constraint binding the call's number.
const number_constraint = "{rax}";

/// The constraint binding the call's result.
const result_constraint = "={rax}";

/// Runs `source` when it is the system call instruction, with its operands bound as std binds them,
/// and returns the call's result. Any other assembly stops the run.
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
    var arguments: [argument_constraints.len]u64 = @splat(0);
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
    return syscall(context, call_number, arguments);
}

/// Services the system call `number`. A number the kernel doesn't know fails as the kernel fails
/// it; a call the interpreter doesn't emulate stops the run.
fn syscall(
    context: os.Context,
    number: u64,
    arguments: [argument_constraints.len]u64,
) os.Error!u64 {
    const call = std.enums.fromInt(Syscall, number) orelse return linux.errorWord(.NOSYS);
    const files = linux.files;
    const position: [2]u64 = .{ arguments[3], arguments[4] };
    const result = switch (call) {
        .openat => files.openat(context, arguments[0], arguments[1], arguments[2], arguments[3]),
        .close => files.close(context, arguments[0]),
        .read => files.read(context, arguments[0], arguments[1], arguments[2], null),
        .pread64 => files.read(context, arguments[0], arguments[1], arguments[2], arguments[3]),
        .readv => files.readv(context, arguments[0], arguments[1], arguments[2], null),
        .preadv => files.readv(context, arguments[0], arguments[1], arguments[2], position),
        .write => files.write(context, arguments[0], arguments[1], arguments[2], null),
        .pwrite64 => files.write(context, arguments[0], arguments[1], arguments[2], arguments[3]),
        .writev => files.writev(context, arguments[0], arguments[1], arguments[2], null),
        .pwritev => files.writev(context, arguments[0], arguments[1], arguments[2], position),
        .lseek => files.lseek(context, arguments[0], arguments[1], arguments[2]),
        .ioctl => files.ioctl(context, arguments[0], arguments[1], arguments[2]),
        .statx => files.statx(
            context,
            arguments[0],
            arguments[1],
            arguments[2],
            arguments[3],
            arguments[4],
        ),
        .getdents64 => files.getdents64(context, arguments[0], arguments[1], arguments[2]),
        .mmap => linux.mmap(
            context,
            arguments[0],
            arguments[1],
            arguments[2],
            arguments[3],
            arguments[4],
            arguments[5],
        ),
        .munmap => linux.munmap(context, arguments[0], arguments[1]),
        .mremap => linux.mremap(
            context,
            arguments[0],
            arguments[1],
            arguments[2],
            arguments[3],
            arguments[4],
        ),
        .getpid, .gettid => linux.getpid(),
        .rt_sigprocmask => linux.signals.rt_sigprocmask(
            context,
            arguments[0],
            arguments[1],
            arguments[2],
            arguments[3],
        ),
        .rt_sigaction => linux.signals.rt_sigaction(
            context,
            arguments[0],
            arguments[1],
            arguments[2],
            arguments[3],
        ),
        .kill => linux.signals.send(context, arguments[0..1], arguments[1], .process),
        .tkill => linux.signals.send(context, arguments[0..1], arguments[1], .thread),
        .tgkill => linux.signals.send(context, arguments[0..2], arguments[2], .thread),
        .sched_getaffinity => linux.sched_getaffinity(
            context,
            arguments[0],
            arguments[1],
            arguments[2],
        ),
        .exit, .exit_group => linux.exit(context, arguments[0]),
        // ? The kernel's calls are an open set it grows release by release; every one the
        // interpreter doesn't emulate stops the run, naming it.
        else => error.Unsupported,
    };
    return result catch |err| switch (err) {
        error.Unsupported => {
            context.process.stop = .{ .syscall = number };
            return error.Unsupported;
        },
        error.Terminated,
        error.Trap,
        error.OutOfMemory,
        error.IllegalBehavior,
        => |other| return other,
    };
}
