//! Linux system calls as the interpreter services them (see `os`). Each function takes a call's
//! arguments as the kernel receives them, as words, and returns the word the kernel returns: a
//! result, or an error number negated (see `std.os.linux.E`). A call the interpreter can't serve
//! the way the kernel does fails with `error.Unsupported`.
//!
//! The architecture's file reads the system call instruction (see `arch_bits`), as std's issues it
//! (see `std.os.linux.x86_64`), and `syscall` services the call it names. The call numbers and the
//! constants come from `std.os.linux`, which describes the host; a session's target is the host
//! (see `Session.standUp`), so they describe the target too.

const std = @import("std");
const builtin = @import("builtin");
const os = @import("../os.zig");
const Memory = @import("../Memory.zig");

const assert = std.debug.assert;
const E = std.os.linux.E;
const MAP = std.os.linux.MAP;
const MREMAP = std.os.linux.MREMAP;
const PROT = std.os.linux.PROT;
const SYS = std.os.linux.SYS;

/// The host architecture's system call instruction, or null on an architecture whose instruction
/// the interpreter doesn't read.
const arch_bits: ?type = switch (builtin.cpu.arch) {
    .x86_64 => @import("linux/x86_64.zig"),
    else => null,
};
pub const files = @import("linux/files.zig");
pub const signals = @import("linux/signals.zig");

/// Linux's interface as the interpreter emulates it.
pub const host: os.Host = .{
    .State = signals.State,
    .Signal = std.os.linux.SIG,
    .Syscall = SYS,
    .exitStatusName = null,
    .assembly = assembly,
    .call = call,
    .fault = fault,
    .hostClose = hostClose,
    .addPreopens = addPreopens,
    .takeHandler = signals.takeHandler,
    .endHandler = signals.endHandler,
};

/// Runs `source`, which reaches the kernel when it is the architecture's system call instruction
/// (see `arch_bits`); any other assembly stops the run.
fn assembly(
    context: os.Context,
    source: []const u8,
    outputs: []const []const u8,
    inputs: []const os.Operand,
) os.Error!u64 {
    const bits = arch_bits orelse return os.stopAssembly(context, source);
    return bits.assembly(context, source, outputs, inputs);
}

/// Services the system call `number` with its six argument words, as many as Linux passes a call.
/// A number the kernel doesn't know fails as the kernel fails it; a call the interpreter doesn't
/// emulate stops the run.
pub fn syscall(context: os.Context, number: u64, arguments: [6]u64) os.Error!u64 {
    const call_number = std.enums.fromInt(SYS, number) orelse return errorWord(.NOSYS);
    const position: [2]u64 = .{ arguments[3], arguments[4] };
    const result = switch (call_number) {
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
        .mmap => mmap(
            context,
            arguments[0],
            arguments[1],
            arguments[2],
            arguments[3],
            arguments[4],
            arguments[5],
        ),
        .munmap => munmap(context, arguments[0], arguments[1]),
        .mremap => mremap(
            context,
            arguments[0],
            arguments[1],
            arguments[2],
            arguments[3],
            arguments[4],
        ),
        .getpid, .gettid => getpid(),
        .rt_sigprocmask => signals.rt_sigprocmask(
            context,
            arguments[0],
            arguments[1],
            arguments[2],
            arguments[3],
        ),
        .rt_sigaction => signals.rt_sigaction(
            context,
            arguments[0],
            arguments[1],
            arguments[2],
            arguments[3],
        ),
        .kill => signals.send(context, arguments[0..1], arguments[1], .process),
        .tkill => signals.send(context, arguments[0..1], arguments[1], .thread),
        .tgkill => signals.send(context, arguments[0..2], arguments[2], .thread),
        .sched_getaffinity => sched_getaffinity(context, arguments[0], arguments[1], arguments[2]),
        .exit, .exit_group => exit(context, arguments[0]),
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

/// Linux provides a program its interface through system calls alone, so every external function
/// stops the run.
fn call(
    context: os.Context,
    library: ?[]const u8,
    name: []const u8,
    arguments: []const u64,
) os.Error!u64 {
    _ = library;
    _ = arguments;
    return os.stopFunction(context, name);
}

/// Ends the run with the signal the kernel sends at `kind` (see `signals.fault`): the access past
/// an overflowed stack faults with `SIGSEGV`, `@trap()`'s illegal instruction with `SIGILL`, and
/// `@breakpoint()`'s breakpoint instruction with `SIGTRAP`.
fn fault(context: os.Context, kind: os.Fault) os.Error {
    return signals.fault(context, switch (kind) {
        .stack_overflow => .SEGV,
        .trap => .ILL,
        .breakpoint => .TRAP,
    });
}

fn hostClose(host_fd: std.Io.File.Handle) void {
    _ = std.os.linux.close(host_fd);
}

/// A Linux process starts with standard input, output and error alone.
fn addPreopens(descriptors: *os.Files) void {
    _ = descriptors;
}

/// The unit the kernel maps memory in.
pub const page_size: u64 = std.heap.page_size_min;

/// The program's process ID, which is also the ID of its one thread: the REPL's own. The program
/// runs in the REPL's process, so its ID and what it opens under `/proc/self` describe the same
/// process. The interpreter delivers a signal to the program as to any process, which differs
/// from the kernel only for a REPL running as process 1, init, whose unhandled
/// signals the kernel ignores.
pub fn processId() u64 {
    return @intCast(std.os.linux.getpid());
}

/// The word the kernel returns for the error `err`: its number, negated.
pub fn errorWord(err: E) u64 {
    return @bitCast(-@as(i64, @backingInt(err)));
}

/// `mmap(addr, length, prot, flags, fd, offset)` for a mapping of readable, writable memory:
/// anonymous, or a private copy of a file the program opened, read through the host descriptor it
/// stands for.
pub fn mmap(
    context: os.Context,
    addr: u64,
    length: u64,
    prot: u64,
    flags: u64,
    fd: u64,
    offset: u64,
) os.Error!u64 {
    if (length == 0) return errorWord(.INVAL);
    if (offset % page_size != 0) return errorWord(.INVAL);
    // ? The mapping type is an exhaustive enum in `MAP`, so its bits are checked before the cast.
    const map_type_bits: u4 = @truncate(flags);
    if (std.enums.fromInt(std.os.linux.MAP_TYPE, map_type_bits) == null) return errorWord(.INVAL);
    const map: MAP = @bitCast(@as(u32, @truncate(flags)));
    const protection: PROT = @bitCast(@as(u32, @truncate(prot)));

    const file: ?std.posix.fd_t = if (map.ANONYMOUS) null else file: {
        const descriptor = context.process.files.get(fd) orelse return errorWord(.BADF);
        switch (descriptor) {
            // ? A pipe doesn't map.
            .input, .output => return errorWord(.NODEV),
            .host, .preopen => |host_fd| break :file host_fd,
        }
    };
    // ? Memory doesn't record per-page protection, a fixed address, or a size class of its own.
    if (protection != PROT{ .READ = true, .WRITE = true }) return error.Unsupported;
    if (map.FIXED or map.FIXED_NOREPLACE) return error.Unsupported;
    if (map.HUGETLB or map.@"32BIT" or map.GROWSDOWN) return error.Unsupported;
    switch (map.TYPE) {
        .PRIVATE => {},
        // ? A process with one thread and no children shares an anonymous mapping with nobody,
        // but a shared mapping of a file writes through to it, which a copy can't.
        .SHARED, .SHARED_VALIDATE => if (file != null) return error.Unsupported,
        .DROPPABLE => return error.Unsupported,
    }

    // ? The kernel takes `addr` as a hint it may pass over, and the interpreter's memory places
    // every mapping at its next free address.
    _ = addr;
    const size = pageForward(length) orelse return errorWord(.NOMEM);
    const id = context.memory.map(size, .fromByteUnits(page_size)) orelse return errorWord(.NOMEM);
    const address = context.memory.get(id).address;
    if (file) |host_fd| {
        const result = try fillFromFile(context, address, length, host_fd, offset);
        if (std.os.linux.errno(result) != .SUCCESS) {
            try unmapOwn(context.memory, address, size);
            return result;
        }
    }
    return address;
}

/// Reads up to `length` bytes of the host file `host_fd` from `offset` into the program's memory at
/// `address`, a private mapping's copy of the file. Bytes past the file's end stay zero, as the
/// kernel maps them in the file's last page. Returns 0, or the kernel's error word.
fn fillFromFile(
    context: os.Context,
    address: u64,
    length: u64,
    host_fd: std.posix.fd_t,
    offset: u64,
) os.Error!u64 {
    const gpa = context.memory.gpa;
    const buffer = try gpa.alloc(u8, @intCast(length));
    defer gpa.free(buffer);

    const host_word: usize = @intCast(host_fd);
    var filled: u64 = 0;
    while (filled < length) {
        const rest = buffer[@intCast(filled)..];
        const position = offset + filled;
        const rest_address = @intFromPtr(rest.ptr);
        const result = std.os.linux.syscall4(.pread64, host_word, rest_address, rest.len, position);
        switch (std.os.linux.errno(result)) {
            .SUCCESS => {},
            // ? The host's read was interrupted, which the program's `mmap` doesn't see.
            .INTR => continue,
            else => return result,
        }
        if (result == 0) break;
        filled += result;
    }
    // ? The mapping at `address` is fresh, so every byte of it is the program's to write.
    const written = try os.userWrite(context, address, buffer[0..@intCast(filled)]);
    assert(written);
    return 0;
}

/// `munmap(addr, length)`: unmaps every page of the range the program mapped.
pub fn munmap(context: os.Context, addr: u64, length: u64) os.Error!u64 {
    if (addr % page_size != 0 or length == 0) return errorWord(.INVAL);
    const size = pageForward(length) orelse return errorWord(.INVAL);

    context.memory.unmap(addr, size) catch |err| switch (err) {
        // ? The range covers memory the program didn't map, such as a global or a function's code,
        // which the interpreter's memory can't take away.
        error.NotMapping => return error.Unsupported,
        error.OutOfMemory, error.IllegalBehavior => |other| return other,
    };
    return 0;
}

/// `mremap(old_address, old_size, new_size, flags, new_address)`: shrinks a mapped range in place,
/// grows it in place when nothing follows it, and otherwise moves it when `MREMAP_MAYMOVE` allows.
pub fn mremap(
    context: os.Context,
    old_address: u64,
    old_size: u64,
    new_size: u64,
    flags: u64,
    new_address: u64,
) os.Error!u64 {
    _ = new_address;
    const remap: MREMAP = @bitCast(@as(u32, @truncate(flags)));
    if (old_address % page_size != 0 or new_size == 0) return errorWord(.INVAL);
    // ? A zero old size duplicates a shared mapping, and the other flags place the result; the
    // interpreter's memory has neither.
    if (old_size == 0 or remap.FIXED or remap.DONTUNMAP) return error.Unsupported;

    const old_len = pageForward(old_size) orelse return errorWord(.INVAL);
    const new_len = pageForward(new_size) orelse return errorWord(.NOMEM);
    const memory = context.memory;
    const old_pointer: Memory.Pointer = .{ .allocation = null, .address = old_address };
    const place = memory.resolve(old_pointer, old_len, .read) catch |err| switch (err) {
        error.IllegalBehavior => return errorWord(.FAULT),
        error.OutOfMemory => |other| return other,
    };
    const id = place.id;
    const offset = place.offset;
    // ? The range lies in memory the program didn't map, such as a global, which the
    // interpreter's memory can't move.
    if (memory.get(id).origin != .mapping) return error.Unsupported;

    if (new_len == old_len) return old_address;
    if (new_len < old_len) {
        try unmapOwn(memory, old_address + new_len, old_len - new_len);
        return old_address;
    }

    if (offset + old_len == memory.get(id).size and try memory.extend(id, offset + new_len)) {
        return old_address;
    }
    if (!remap.MAYMOVE) return errorWord(.NOMEM);

    const moved = memory.map(new_len, .fromByteUnits(page_size)) orelse return errorWord(.NOMEM);
    try memory.get(moved).bytes.copy(memory.gpa, 0, memory.get(id).bytes, offset, old_len);
    try unmapOwn(memory, old_address, old_len);
    return memory.get(moved).address;
}

/// `getpid()` and `gettid()`: the program is one process with one thread.
pub fn getpid() u64 {
    return processId();
}

/// `sched_getaffinity(pid, cpusetsize, mask)`: the interpreter runs the program's one thread, so
/// the process has one CPU. The kernel writes a mask of its own size, a word for one CPU, and
/// returns that size.
pub fn sched_getaffinity(context: os.Context, pid: u64, cpusetsize: u64, mask: u64) os.Error!u64 {
    if (pid != 0 and pid != processId()) return errorWord(.SRCH);
    const mask_size = @sizeOf(u64);
    if (cpusetsize < mask_size or cpusetsize % mask_size != 0) return errorWord(.INVAL);

    var mask_bytes: [mask_size]u8 = undefined;
    std.mem.writeInt(u64, &mask_bytes, 1, .little);
    if (!try os.userWrite(context, mask, &mask_bytes)) return errorWord(.FAULT);
    return mask_size;
}

/// `exit(status)` and `exit_group(status)`: the program's process ends, and so does the run.
pub fn exit(context: os.Context, status: u64) os.Error!u64 {
    context.process.stop = .{ .exited = @as(u8, @truncate(status)) };
    return error.Terminated;
}

/// Unmaps a range the caller found in one mapping.
fn unmapOwn(memory: *Memory, address: u64, len: u64) Memory.Error!void {
    memory.unmap(address, len) catch |err| switch (err) {
        error.NotMapping => unreachable,
        error.OutOfMemory, error.IllegalBehavior => |other| return other,
    };
}

/// `len` rounded up to whole pages, or null when that overflows a word.
fn pageForward(len: u64) ?u64 {
    if (len > std.math.maxInt(u64) - (page_size - 1)) return null;
    return std.mem.alignForward(u64, len, page_size);
}
