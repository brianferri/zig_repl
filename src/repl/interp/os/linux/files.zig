//! The program's file descriptor calls. Standard input, output and error are pipes whose other ends
//! are the session's (see `os.Files`): output goes to the session's output, and input reads
//! as a pipe nobody writes to. Every other descriptor stands for one of the REPL's own, and a call
//! on it is forwarded to the REPL's own kernel as the program made it: the program's descriptors
//! are translated to the host's, its buffers are copied between its memory and the host's, and the
//! kernel's result comes back, errors included.

const std = @import("std");
const os = @import("../../os.zig");
const linux_os = @import("../linux.zig");
const Memory = @import("../../Memory.zig");

const linux = std.os.linux;
const errorWord = linux_os.errorWord;

/// A program descriptor as the host's, or the word the call returns before reaching the host.
const Translated = union(enum) {
    host: usize,
    returned: u64,
};

/// `openat(dirfd, pathname, flags, mode)`, forwarded: the file the host's kernel opens takes the
/// program's lowest free descriptor. A path under `/proc/self` describes the REPL's process, which
/// the program runs in (see `linux.processId`).
pub fn openat(context: os.Context, dirfd: u64, pathname: u64, flags: u64, mode: u64) os.Error!u64 {
    const path = switch (try os.userString(context, pathname, linux.PATH_MAX - 1)) {
        .string => |string| string,
        .fault => return errorWord(.FAULT),
        .too_long => return errorWord(.NAMETOOLONG),
    };
    const host_dirfd = switch (directory(context, dirfd, path)) {
        .host => |host| host,
        .returned => |word| return word,
    };

    const result = linux.syscall4(.openat, host_dirfd, @intFromPtr(path.ptr), flags, mode);
    if (linux.errno(result) != .SUCCESS) return result;
    const host_fd: std.posix.fd_t = @intCast(result);
    return context.process.files.add(.{ .host = host_fd }) orelse {
        // ? The REPL opened the host descriptor for this open alone, and it fails.
        _ = linux.close(host_fd);
        return errorWord(.MFILE);
    };
}

/// `close(fd)`: closes a pipe end of the session's, or forwards to the host's descriptor. A file
/// the running line found open stays open on a duplicate the host makes, for a failed run to put
/// back (see `Files.closes_deferred`), and the program's descriptor closes as it asked, so it sees
/// the kernel's result.
pub fn close(context: os.Context, fd: u64) os.Error!u64 {
    const files = &context.process.files;
    const descriptor = files.get(fd) orelse return errorWord(.BADF);
    const host_fd = switch (descriptor) {
        .input, .output, .preopen => {
            files.remove(fd);
            return 0;
        },
        .host => |host_fd| host_fd,
    };
    if (!files.foundOpen(fd)) {
        files.remove(fd);
        return linux.close(host_fd);
    }

    try files.closes_deferred.ensureUnusedCapacity(context.memory.gpa, 1);
    const duplicate = linux.dup(host_fd);
    // ? A failed run puts the file back from the duplicate, so a failed `dup` is a close the
    // interpreter can't emulate.
    if (linux.errno(duplicate) != .SUCCESS) return error.Unsupported;
    files.deferClose(fd, @intCast(duplicate));
    return linux.close(host_fd);
}

/// `read(fd, buf, count)`, and `pread64(fd, buf, count, offset)` with an offset.
pub fn read(context: os.Context, fd: u64, buf: u64, count: u64, offset: ?u64) os.Error!u64 {
    const host_fd = switch (readable(context, fd, offset != null)) {
        .host => |host| host,
        .returned => |word| return word,
    };
    if (count == 0) return 0;
    return if (offset) |position|
        hostRead(context, .pread64, host_fd, buf, count, position)
    else
        hostRead(context, .read, host_fd, buf, count, null);
}

/// Makes the host read `number` from `host_fd` into a buffer of the REPL's own, at `position`
/// when the call takes one, and copies the bytes it read to the program's `count` bytes at
/// `address`. A program buffer outside writable memory fails with `EFAULT` before the host reads.
fn hostRead(
    context: os.Context,
    number: linux.SYS,
    host_fd: usize,
    address: u64,
    count: u64,
    position: ?u64,
) os.Error!u64 {
    const buffer = try os.hostReadBuffer(context, address, count) orelse return errorWord(.FAULT);
    defer context.memory.gpa.free(buffer);
    const buffer_address = @intFromPtr(buffer.ptr);
    const result = if (position) |offset|
        linux.syscall4(number, host_fd, buffer_address, count, offset)
    else
        linux.syscall3(number, host_fd, buffer_address, count);
    if (linux.errno(result) != .SUCCESS) return result;

    try os.copyHostRead(context, address, buffer[0..result]);
    return result;
}

/// `readv(fd, iov, iovcnt)`, and `preadv(fd, iov, iovcnt, pos_l, pos_h)` with a position: the
/// kernel fills host buffers, and the bytes it read go to the program's buffers in order.
pub fn readv(
    context: os.Context,
    fd: u64,
    iov: u64,
    iovcnt: u64,
    position: ?[2]u64,
) os.Error!u64 {
    const host_fd = switch (readable(context, fd, position != null)) {
        .host => |host| host,
        .returned => |word| return word,
    };
    if (iovcnt > linux.IOV_MAX) return errorWord(.INVAL);

    const gpa = context.memory.gpa;
    const program_iovecs = try os.programIovecs(context, iov, iovcnt) orelse {
        return errorWord(.FAULT);
    };
    defer gpa.free(program_iovecs);
    const host_iovecs = try os.hostReadIovecs(context, program_iovecs) orelse {
        return errorWord(.FAULT);
    };
    defer os.freeHostReadIovecs(context, host_iovecs);

    const host_iov = @intFromPtr(host_iovecs.ptr);
    const result = if (position) |words|
        linux.syscall5(.preadv, host_fd, host_iov, iovcnt, words[0], words[1])
    else
        linux.syscall3(.readv, host_fd, host_iov, iovcnt);
    if (linux.errno(result) != .SUCCESS) return result;

    try os.copyRead(context, program_iovecs, host_iovecs, result);
    return result;
}

/// `write(fd, buf, count)`, and `pwrite64(fd, buf, count, offset)` with an offset.
pub fn write(context: os.Context, fd: u64, buf: u64, count: u64, offset: ?u64) os.Error!u64 {
    const descriptor = context.process.files.get(fd) orelse return errorWord(.BADF);
    switch (descriptor) {
        .input => return errorWord(.BADF),
        .output => {
            if (offset != null) return errorWord(.SPIPE);
            if (count == 0) return 0;
            const data = try os.userBytes(context, buf, count) orelse return errorWord(.FAULT);
            return os.output(context, data) orelse errorWord(.NOSPC);
        },
        .host, .preopen => |host_fd| {
            const data = try os.userBytes(context, buf, count) orelse return errorWord(.FAULT);
            const host: usize = @intCast(host_fd);
            return if (offset) |position|
                linux.syscall4(.pwrite64, host, @intFromPtr(data.ptr), data.len, position)
            else
                linux.syscall3(.write, host, @intFromPtr(data.ptr), data.len);
        },
    }
}

/// `writev(fd, iov, iovcnt)`, and `pwritev(fd, iov, iovcnt, pos_l, pos_h)` with a position. A
/// pipe takes each buffer in turn, and a buffer that faults after some bytes are written ends the
/// call with those bytes; a host descriptor takes the program's buffers as they are.
pub fn writev(
    context: os.Context,
    fd: u64,
    iov: u64,
    iovcnt: u64,
    position: ?[2]u64,
) os.Error!u64 {
    const descriptor = context.process.files.get(fd) orelse return errorWord(.BADF);
    if (iovcnt > linux.IOV_MAX) return errorWord(.INVAL);
    switch (descriptor) {
        .input => return errorWord(.BADF),
        .output => {
            if (position != null) return errorWord(.SPIPE);
            return writevOutput(context, iov, iovcnt);
        },
        .host, .preopen => |host_fd| {
            return writevHost(context, @intCast(host_fd), iov, iovcnt, position);
        },
    }
}

/// Writes the buffers to the session's output. The kernel returns the bytes written before a fault
/// or a full device, and the error when it stops before any.
fn writevOutput(context: os.Context, iov: u64, iovcnt: u64) os.Error!u64 {
    const gpa = context.memory.gpa;
    const program_iovecs = try os.programIovecs(context, iov, iovcnt) orelse {
        return errorWord(.FAULT);
    };
    defer gpa.free(program_iovecs);
    const output_write = try os.writeOutput(context, program_iovecs);
    const stopped = output_write.stopped orelse return output_write.written;
    if (output_write.written != 0) return output_write.written;
    return errorWord(switch (stopped) {
        .fault => .FAULT,
        .full => .NOSPC,
    });
}

fn writevHost(
    context: os.Context,
    host_fd: usize,
    iov: u64,
    iovcnt: u64,
    position: ?[2]u64,
) os.Error!u64 {
    const host_iovecs = try os.hostWriteIovecs(context, iov, iovcnt) orelse {
        return errorWord(.FAULT);
    };
    defer context.memory.gpa.free(host_iovecs);

    const host_iov = @intFromPtr(host_iovecs.ptr);
    return if (position) |words|
        linux.syscall5(.pwritev, host_fd, host_iov, iovcnt, words[0], words[1])
    else
        linux.syscall3(.writev, host_fd, host_iov, iovcnt);
}

/// `lseek(fd, offset, whence)`. A pipe can't seek.
pub fn lseek(context: os.Context, fd: u64, offset: u64, whence: u64) os.Error!u64 {
    const descriptor = context.process.files.get(fd) orelse return errorWord(.BADF);
    return switch (descriptor) {
        .input, .output => errorWord(.SPIPE),
        .host, .preopen => |host_fd| linux.syscall3(.lseek, @intCast(host_fd), offset, whence),
    };
}

/// `ioctl(fd, request, arg)`. Every terminal request (the `T` group) on a pipe fails with
/// `ENOTTY`, as the kernel fails it for a descriptor that isn't a terminal. A request on a host
/// descriptor is forwarded when `host_requests` lists it.
pub fn ioctl(context: os.Context, fd: u64, request: u64, argument: u64) os.Error!u64 {
    const descriptor = context.process.files.get(fd) orelse return errorWord(.BADF);
    const fields: linux.IOCTL.Request = @bitCast(@as(u32, @truncate(request)));
    return switch (descriptor) {
        .input, .output => if (fields.io_type == 'T') errorWord(.NOTTY) else error.Unsupported,
        .host, .preopen => |host_fd| hostIoctl(context, @intCast(host_fd), request, argument),
    };
}

/// A request forwarded to a host descriptor, with its argument: a buffer of `size` bytes that the
/// kernel reads, writes or both, and that doesn't contain pointers the kernel follows, so a copy
/// of it in the REPL's memory serves the call.
const HostRequest = struct {
    request: u32,
    size: usize,
    kernel_reads: bool,
    kernel_writes: bool,
};

/// The requests std makes (see `std.Io.Threaded`): a terminal's size, and an interface's index by
/// its name. Any other request means what it says with its argument, so it stops the run.
const host_requests = [_]HostRequest{
    .{
        .request = linux.T.IOCGWINSZ,
        .size = @sizeOf(linux.winsize),
        .kernel_reads = false,
        .kernel_writes = true,
    },
    .{
        .request = linux.SIOCGIFINDEX,
        .size = @sizeOf(linux.ifreq),
        .kernel_reads = true,
        .kernel_writes = true,
    },
};

/// Forwards `request` on `host_fd` with a copy of the program's argument at `argument`, and
/// copies back what the kernel wrote.
fn hostIoctl(context: os.Context, host_fd: usize, request: u64, argument: u64) os.Error!u64 {
    const host_request = for (host_requests) |host_request| {
        if (host_request.request == @as(u32, @truncate(request))) break host_request;
    } else return error.Unsupported;

    const gpa = context.memory.gpa;
    const buffer = try gpa.alloc(u8, host_request.size);
    defer gpa.free(buffer);
    if (host_request.kernel_reads) {
        const data = try os.userBytes(context, argument, buffer.len) orelse {
            return errorWord(.FAULT);
        };
        @memcpy(buffer, data);
    }
    if (host_request.kernel_writes and !try os.userWritable(context, argument, buffer.len)) {
        return errorWord(.FAULT);
    }
    const result = linux.syscall3(.ioctl, host_fd, request, @intFromPtr(buffer.ptr));
    if (linux.errno(result) != .SUCCESS) return result;
    if (host_request.kernel_writes) try os.copyHostRead(context, argument, buffer);
    return result;
}

/// `statx(dirfd, pathname, flags, mask, statxbuf)`: a pipe's status, or the host's, forwarded.
pub fn statx(
    context: os.Context,
    dirfd: u64,
    pathname: u64,
    flags: u64,
    mask: u64,
    statxbuf: u64,
) os.Error!u64 {
    const path = switch (try os.userString(context, pathname, linux.PATH_MAX - 1)) {
        .string => |string| string,
        .fault => return errorWord(.FAULT),
        .too_long => return errorWord(.NAMETOOLONG),
    };
    if (path.len == 0 and flags & linux.AT.EMPTY_PATH != 0) {
        const descriptor = context.process.files.get(dirfd) orelse return errorWord(.BADF);
        switch (descriptor) {
            .input, .output => return statxPipe(context, statxbuf),
            .host, .preopen => {},
        }
    }
    const host_dirfd = switch (directory(context, dirfd, path)) {
        .host => |host| host,
        .returned => |word| return word,
    };

    var buffer: linux.Statx = undefined;
    const host_path = @intFromPtr(path.ptr);
    const result = linux.syscall5(.statx, host_dirfd, host_path, flags, mask, @intFromPtr(&buffer));
    if (linux.errno(result) != .SUCCESS) return result;
    if (!try os.userWrite(context, statxbuf, std.mem.asBytes(&buffer))) return errorWord(.FAULT);
    return result;
}

/// `getdents64(fd, dirp, count)`. A pipe isn't a directory.
pub fn getdents64(context: os.Context, fd: u64, dirp: u64, count: u64) os.Error!u64 {
    const descriptor = context.process.files.get(fd) orelse return errorWord(.BADF);
    const host_fd: usize = switch (descriptor) {
        .input, .output => return errorWord(.NOTDIR),
        .host, .preopen => |host| @intCast(host),
    };
    return hostRead(context, .getdents64, host_fd, dirp, count, null);
}

/// The host descriptor a read from `fd` goes to. Standard input reads as the end of a pipe nobody
/// writes to, and a pipe can't read at a position; standard output and error can't be read.
fn readable(context: os.Context, fd: u64, positional: bool) Translated {
    const descriptor = context.process.files.get(fd) orelse
        return .{ .returned = errorWord(.BADF) };
    return switch (descriptor) {
        .input => .{ .returned = if (positional) errorWord(.SPIPE) else 0 },
        .output => .{ .returned = errorWord(.BADF) },
        .host, .preopen => |host_fd| .{ .host = @intCast(host_fd) },
    };
}

/// The host directory descriptor a path relative to the program's `dirfd` resolves against: the
/// working directory for `AT_FDCWD`, which the program shares with the REPL, or the host
/// descriptor `dirfd` stands for. An absolute path ignores the directory, as the kernel does.
fn directory(context: os.Context, dirfd: u64, path: []const u8) Translated {
    const at_fdcwd: usize = @bitCast(@as(isize, linux.AT.FDCWD));
    if (std.fs.path.isAbsolute(path)) return .{ .host = at_fdcwd };
    const program_dirfd: i32 = @truncate(@as(i64, @bitCast(dirfd)));
    if (program_dirfd == linux.AT.FDCWD) return .{ .host = at_fdcwd };

    const descriptor = context.process.files.get(dirfd) orelse
        return .{ .returned = errorWord(.BADF) };
    return switch (descriptor) {
        .input, .output => .{ .returned = errorWord(.NOTDIR) },
        .host, .preopen => |host_fd| .{ .host = @intCast(host_fd) },
    };
}

/// Writes the status of a pipe at `statxbuf`, as `statx` gives it for one: an empty FIFO the
/// process may read and write.
fn statxPipe(context: os.Context, statxbuf: u64) os.Error!u64 {
    var buffer = std.mem.zeroes(linux.Statx);
    buffer.mask = .{ .TYPE = true, .MODE = true, .NLINK = true, .SIZE = true, .BLOCKS = true };
    buffer.mode = linux.S.IFIFO | 0o600;
    buffer.nlink = 1;
    buffer.blksize = std.heap.page_size_min;
    if (!try os.userWrite(context, statxbuf, std.mem.asBytes(&buffer))) return errorWord(.FAULT);
    return 0;
}
