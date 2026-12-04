//! The program's signals, as the kernel stores them for a process with one thread: a mask of the
//! signals blocked from delivery, the signals sent while blocked, and an action for each signal
//! (see https://man7.org/linux/man-pages/man7/signal.7.html). A signal the process sends itself is
//! delivered at once unless blocked, and a blocked one when the mask unblocks it.
//!
//! A delivered signal takes its action: its default ends the process, or leaves it be for a
//! signal whose default is to be ignored, and an ignored signal leaves it be. A handler the
//! program installs runs as the kernel runs one, on the way back to the program (see
//! `takeHandler`): with the action's mask, and the signal itself, blocked until it returns.

const std = @import("std");
const builtin = @import("builtin");
const os = @import("../../os.zig");
const linux_os = @import("../linux.zig");

const assert = std.debug.assert;
const linux = std.os.linux;
const SIG = linux.SIG;
const errorWord = linux_os.errorWord;

/// The bytes of the kernel's signal set, which `rt_sigprocmask` and `rt_sigaction` take.
const sigset_bytes = linux.NSIG / 8;

/// A signal's action as the kernel takes it from `rt_sigaction`, in `linux.k_sigaction`'s layout.
/// The bytes are stored as the program wrote them, since a handler address the program passes
/// needn't be a valid function pointer.
const Action = [@sizeOf(linux.k_sigaction)]u8;

/// The handler address of the default action, `SIG_DFL`, and of ignoring, `SIG_IGN`. std declares
/// them as optional handlers, `SIG_DFL` as the null one.
const handler_default: usize = if (SIG.DFL) |handler| @intFromPtr(handler) else 0;
const handler_ignore: usize = if (SIG.IGN) |handler| @intFromPtr(handler) else 0;

/// What the kernel stores about the program's signals.
pub const State = struct {
    /// The signals blocked from delivery, bit `n - 1` for signal `n`.
    blocked: u64 = 0,
    /// The signals sent while blocked, which wait for the mask to unblock them.
    pending: u64 = 0,
    /// The delivered signals whose handlers run on the way back to the program (see
    /// `takeHandler`).
    handlers_due: u64 = 0,
    /// The pending and due signals a thread sent itself (`tkill`, `tgkill`), whose `siginfo_t`
    /// says so; the rest were sent to the process (`kill`).
    sent_to_thread: u64 = 0,
    /// Each signal's action, by signal number less one: every one the default to begin with.
    actions: [linux.NSIG - 1]Action = @splat(@splat(0)),
};

/// `rt_sigprocmask(how, set, oldset, sigsetsize)`: writes the mask at `oldset`, and blocks,
/// unblocks or sets the signals at `set`. `SIGKILL` and `SIGSTOP` can't be blocked. Signals the new
/// mask unblocks are delivered.
pub fn rt_sigprocmask(
    context: os.Context,
    how: u64,
    set: u64,
    oldset: u64,
    sigsetsize: u64,
) os.Error!u64 {
    if (sigsetsize != sigset_bytes) return errorWord(.INVAL);
    const state = &context.process.state;

    var requested: u64 = 0;
    if (set != 0) {
        const bytes = try os.userBytes(context, set, sigset_bytes) orelse return errorWord(.FAULT);
        requested = std.mem.readInt(u64, bytes[0..8], .little);
    }
    if (oldset != 0) {
        var old: [8]u8 = undefined;
        std.mem.writeInt(u64, &old, state.blocked, .little);
        if (!try os.userWrite(context, oldset, &old)) return errorWord(.FAULT);
    }
    if (set == 0) return 0;

    const blocked = switch (how) {
        SIG.BLOCK => state.blocked | requested,
        SIG.UNBLOCK => state.blocked & ~requested,
        SIG.SETMASK => requested,
        else => return errorWord(.INVAL),
    };
    state.blocked = blocked & ~(bit(.KILL) | bit(.STOP));
    try deliverPending(context);
    return 0;
}

/// `rt_sigaction(signum, act, oldact, sigsetsize)`: writes signal `signum`'s action at `oldact`,
/// and installs the one at `act`. `SIGKILL` and `SIGSTOP` stay at their default.
pub fn rt_sigaction(
    context: os.Context,
    signum: u64,
    act: u64,
    oldact: u64,
    sigsetsize: u64,
) os.Error!u64 {
    if (sigsetsize != sigset_bytes) return errorWord(.INVAL);
    if (signum == 0 or signum >= linux.NSIG) return errorWord(.INVAL);
    const action = &context.process.state.actions[@intCast(signum - 1)];

    if (oldact != 0 and !try os.userWrite(context, oldact, action)) return errorWord(.FAULT);
    if (act == 0) return 0;
    const catchable = signum != @backingInt(SIG.KILL) and signum != @backingInt(SIG.STOP);
    if (!catchable) return errorWord(.INVAL);

    const bytes = try os.userBytes(context, act, action.len) orelse return errorWord(.FAULT);
    @memcpy(action, bytes);
    return 0;
}

/// `kill(pid, sig)`, `tkill(tid, sig)` and `tgkill(tgid, tid, sig)`, where every ID names the
/// program's one process and thread: sends the signal to the program, to its thread for `tkill`
/// and `tgkill`. Signal 0 checks that the process exists.
pub fn send(
    context: os.Context,
    ids: []const u64,
    signum: u64,
    target: enum { process, thread },
) os.Error!u64 {
    for (ids) |id| {
        if (id != linux_os.processId()) return errorWord(.SRCH);
    }
    if (signum >= linux.NSIG) return errorWord(.INVAL);
    if (signum == 0) return 0;

    const state = &context.process.state;
    const signal_bit = @as(u64, 1) << @intCast(signum - 1);
    state.pending |= signal_bit;
    switch (target) {
        .process => state.sent_to_thread &= ~signal_bit,
        .thread => state.sent_to_thread |= signal_bit,
    }
    try deliverPending(context);
    return 0;
}

/// Delivers every pending signal the mask doesn't block, lowest first, as the kernel does on the
/// way back to the program.
fn deliverPending(context: os.Context) os.Error!void {
    const state = &context.process.state;
    while (state.pending & ~state.blocked != 0) {
        const index: u6 = @intCast(@ctz(state.pending & ~state.blocked));
        state.pending &= ~(@as(u64, 1) << index);
        try deliver(context, @as(u32, index) + 1);
    }
}

/// The handler address of signal `signum`'s action.
fn handlerOf(state: *const State, signum: u32) usize {
    const action = &state.actions[signum - 1];
    const handler_offset = @offsetOf(linux.k_sigaction, "handler");
    const handler_bytes = action[handler_offset..][0..@sizeOf(usize)];
    return std.mem.readInt(usize, handler_bytes, builtin.cpu.arch.endian());
}

/// Delivers `signal`, which an instruction raises as it faults, as the kernel forces a fault's
/// signal: its default action ends the process, even when the program blocks or ignores it (see
/// `force_sig_info_to_task` in https://github.com/torvalds/linux/blob/master/kernel/signal.c). A
/// handler the program installed and doesn't block stops the run: the kernel would run the
/// faulting instruction again once the handler returns.
pub fn fault(context: os.Context, signal: SIG) os.Error {
    const signum: u32 = @backingInt(signal);
    const state = &context.process.state;
    const handler = handlerOf(state, signum);
    const blocked = state.blocked & bit(signal) != 0;
    if (!blocked and handler != handler_default and handler != handler_ignore) {
        return error.Unsupported;
    }
    assert(defaultAction(signum) == .terminate);
    context.process.stop = .{ .signaled = signum };
    return error.Terminated;
}

/// Takes signal `signum`'s action. A handler the program installed runs on the way back to the
/// program (see `takeHandler`).
fn deliver(context: os.Context, signum: u32) os.Error!void {
    const state = &context.process.state;
    const handler = handlerOf(state, signum);
    if (handler == handler_ignore) return;
    if (handler != handler_default) {
        state.handlers_due |= @as(u64, 1) << @intCast(signum - 1);
        return;
    }

    switch (defaultAction(signum)) {
        .terminate => {
            context.process.stop = .{ .signaled = signum };
            return error.Terminated;
        },
        .ignore => {},
        // ? A stopped process waits for `SIGCONT` from another process, which the session isn't.
        .stop => return error.Unsupported,
    }
}

/// The `si_code` of a signal `kill` sent, and of one `tkill` or `tgkill` sent, which std doesn't
/// declare (see https://github.com/torvalds/linux/blob/master/include/uapi/asm-generic/siginfo.h).
const si_user: i32 = 0;
const si_tkill: i32 = -6;

/// The next due handler's call, lowest signal first, set up as the kernel sets one up: the
/// action's mask, and the signal itself unless `SA_NODEFER`, join the blocked signals until the
/// handler returns; `SA_RESETHAND` puts the default action back; an `SA_SIGINFO` handler takes
/// the signal's `siginfo_t` and a null context.
pub fn takeHandler(context: os.Context) os.Error!?os.HandlerCall {
    const state = &context.process.state;
    if (state.handlers_due == 0) return null;
    const index: u6 = @intCast(@ctz(state.handlers_due));
    const signal_bit = @as(u64, 1) << index;
    state.handlers_due &= ~signal_bit;
    const signum: u32 = @as(u32, index) + 1;

    const handler = handlerOf(state, signum);
    const action = &state.actions[signum - 1];
    const flags_bytes = action[@offsetOf(linux.k_sigaction, "flags")..][0..@sizeOf(c_ulong)];
    const flags = std.mem.readInt(c_ulong, flags_bytes, builtin.cpu.arch.endian());
    const mask_bytes = action[@offsetOf(linux.k_sigaction, "mask")..][0..8];
    const mask = std.mem.readInt(u64, mask_bytes, builtin.cpu.arch.endian());

    const restore = state.blocked;
    var blocked = state.blocked | mask;
    if (flags & linux.SA.NODEFER == 0) blocked |= signal_bit;
    state.blocked = blocked & ~(bit(.KILL) | bit(.STOP));
    if (flags & linux.SA.RESETHAND != 0) action.* = @splat(0);

    if (flags & linux.SA.SIGINFO == 0) {
        return .{
            .address = handler,
            .arguments = .{ signum, 0, 0 },
            .argument_count = 1,
            .restore = restore,
        };
    }
    const sent_to_thread = state.sent_to_thread & signal_bit != 0;
    const info = try signalInfo(context, signum, if (sent_to_thread) si_tkill else si_user);
    return .{
        .address = handler,
        .arguments = .{ signum, info, 0 },
        .argument_count = 3,
        .restore = restore,
    };
}

/// Puts back the mask a handler's call replaced, frees its `siginfo_t`, and delivers the signals
/// the restored mask unblocks.
pub fn endHandler(context: os.Context, call: os.HandlerCall) os.Error!void {
    context.process.state.blocked = call.restore;
    if (call.argument_count == 3) {
        context.memory.unmap(call.arguments[1], page_size) catch |err| switch (err) {
            // ? `signalInfo` mapped it, and the program can't unmap memory it didn't map.
            error.NotMapping, error.IllegalBehavior => unreachable,
            error.OutOfMemory => |other| return other,
        };
    }
    try deliverPending(context);
}

const page_size = std.heap.page_size_min;

/// A `siginfo_t` for signal `signum`, sent with `code` by the program's own process, in a new
/// mapping of the program's memory.
fn signalInfo(context: os.Context, signum: u32, code: i32) os.Error!u64 {
    const id = context.memory.map(page_size, .fromByteUnits(page_size)) orelse {
        return error.OutOfMemory;
    };
    const address = context.memory.get(id).address;

    const Info = linux.siginfo_t;
    const endian = builtin.cpu.arch.endian();
    var bytes: [@sizeOf(Info)]u8 = @splat(0);
    std.mem.writeInt(u32, bytes[@offsetOf(Info, "signo")..][0..4], signum, endian);
    std.mem.writeInt(i32, bytes[@offsetOf(Info, "code")..][0..4], code, endian);
    const sender = @offsetOf(Info, "fields");
    std.mem.writeInt(i32, bytes[sender..][0..4], @intCast(linux_os.processId()), endian);
    std.mem.writeInt(u32, bytes[sender + 4 ..][0..4], linux.getuid(), endian);
    // ? The mapping was made above, and the program hasn't run since.
    const written = try os.userWrite(context, address, &bytes);
    assert(written);
    return address;
}

/// What a signal does by default (see signal(7)): end the process, with a core dump for some; be
/// ignored; or stop the process until `SIGCONT`, which `SIGCONT` itself ignores when it is running.
fn defaultAction(signum: u32) enum { terminate, ignore, stop } {
    const signal = std.enums.fromInt(SIG, signum) orelse return .terminate;
    return switch (signal) {
        .CHLD, .URG, .WINCH, .CONT => .ignore,
        .STOP, .TSTP, .TTIN, .TTOU => .stop,
        else => .terminate,
    };
}

fn bit(signal: SIG) u64 {
    return @as(u64, 1) << @intCast(@backingInt(signal) - 1);
}
