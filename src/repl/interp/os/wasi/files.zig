//! The program's file descriptor calls on WASI. Standard input, output and error are pipes the
//! session holds the other ends of (see `os.Files`), and the program's preopened directories are
//! the REPL's own, at the same numbers. A call on any other descriptor is forwarded to the REPL's
//! own WASI host as the program made it: its descriptors translated to the host's, its buffers
//! copied between its memory and the host's, and the host's error number returned.

const std = @import("std");
const os = @import("../../os.zig");
const Memory = @import("../../Memory.zig");

const wasi = std.os.wasi;
const Files = os.Files;

/// A program descriptor translated to the host's, or the error number the call returns without
/// the host.
const Translated = union(enum) {
    host: wasi.fd_t,
    returned: wasi.errno_t,
};

/// Adds the REPL's preopened directories to `files`, at the numbers its host gave them, which run
/// from the first after standard error until the first that isn't preopened.
pub fn addPreopens(files: *Files) void {
    var fd: usize = 3;
    while (fd < Files.descriptors_max) : (fd += 1) {
        var prestat: wasi.prestat_t = undefined;
        if (wasi.fd_prestat_get(@intCast(fd), &prestat) != .SUCCESS) return;
        files.descriptors[fd] = .{ .preopen = @intCast(fd) };
    }
}

/// `fd_write(fd, iovs, iovs_len, nwritten)`: writes each buffer in turn, storing the bytes written
/// at `nwritten`. Standard output and error go to the session's output, and standard input can't be
/// written.
pub fn fdWrite(
    context: os.Context,
    fd: u64,
    iovs: u64,
    iovs_len: u64,
    nwritten: u64,
) os.Error!wasi.errno_t {
    const descriptor = context.process.files.get(fd) orelse return .BADF;
    const written: usize = switch (descriptor) {
        .input => return .NOTCAPABLE,
        .output => written: {
            const gpa = context.memory.gpa;
            const program_iovecs = try os.programIovecs(context, iovs, iovs_len) orelse {
                return .FAULT;
            };
            defer gpa.free(program_iovecs);
            // ? A fault fails the whole call, and a full output fails it when nothing was written.
            const output_write = try os.writeOutput(context, program_iovecs);
            if (output_write.stopped) |stopped| switch (stopped) {
                .fault => return .FAULT,
                .full => if (output_write.written == 0) return .NOSPC,
            };
            break :written @intCast(output_write.written);
        },
        .host, .preopen => |host_fd| written: {
            const host_iovecs = try os.hostWriteIovecs(context, iovs, iovs_len) orelse {
                return .FAULT;
            };
            defer context.memory.gpa.free(host_iovecs);
            var written: usize = 0;
            const errno = wasi.fd_write(host_fd, host_iovecs.ptr, host_iovecs.len, &written);
            if (errno != .SUCCESS) return errno;
            break :written written;
        },
    };
    if (!try os.userWrite(context, nwritten, std.mem.asBytes(&written))) return .FAULT;
    return .SUCCESS;
}

/// `fd_pwrite(fd, iovs, iovs_len, offset, nwritten)`. A pipe can't write at a position.
pub fn fdPwrite(
    context: os.Context,
    fd: u64,
    iovs: u64,
    iovs_len: u64,
    offset: u64,
    nwritten: u64,
) os.Error!wasi.errno_t {
    const host_fd = switch (seekable(context, fd)) {
        .host => |host| host,
        .returned => |errno| return errno,
    };
    const host_iovecs = try os.hostWriteIovecs(context, iovs, iovs_len) orelse return .FAULT;
    defer context.memory.gpa.free(host_iovecs);
    var written: usize = 0;
    const errno = wasi.fd_pwrite(host_fd, host_iovecs.ptr, host_iovecs.len, offset, &written);
    if (errno != .SUCCESS) return errno;
    if (!try os.userWrite(context, nwritten, std.mem.asBytes(&written))) return .FAULT;
    return .SUCCESS;
}

/// `fd_read(fd, iovs, iovs_len, nread)`, and `fd_pread(fd, iovs, iovs_len, offset, nread)` with an
/// offset. Standard input reads as the end of a pipe nobody writes to, and standard output and
/// error can't be read.
pub fn fdRead(
    context: os.Context,
    fd: u64,
    iovs: u64,
    iovs_len: u64,
    offset: ?u64,
    nread: u64,
) os.Error!wasi.errno_t {
    const descriptor = context.process.files.get(fd) orelse return .BADF;
    const host_fd = switch (descriptor) {
        .input => {
            if (offset != null) return .SPIPE;
            const read: usize = 0;
            if (!try os.userWrite(context, nread, std.mem.asBytes(&read))) return .FAULT;
            return .SUCCESS;
        },
        .output => return .NOTCAPABLE,
        .host, .preopen => |host_fd| host_fd,
    };

    const gpa = context.memory.gpa;
    const program_iovecs = try os.programIovecs(context, iovs, iovs_len) orelse return .FAULT;
    defer gpa.free(program_iovecs);
    const host_iovecs = try os.hostReadIovecs(context, program_iovecs) orelse return .FAULT;
    defer os.freeHostReadIovecs(context, host_iovecs);

    var read: usize = 0;
    const errno = if (offset) |position|
        wasi.fd_pread(host_fd, host_iovecs.ptr, host_iovecs.len, position, &read)
    else
        wasi.fd_read(host_fd, host_iovecs.ptr, host_iovecs.len, &read);
    if (errno != .SUCCESS) return errno;

    try os.copyRead(context, program_iovecs, host_iovecs, read);
    if (!try os.userWrite(context, nread, std.mem.asBytes(&read))) return .FAULT;
    return .SUCCESS;
}

/// `fd_close(fd)`: closes the program's descriptor, and the host's when the program opened it in
/// the running line. A file the line found open stays open on its host descriptor until the run
/// succeeds, for a failed run to put back (see `Files.closes_deferred`); WASI preview 1 can't
/// duplicate a descriptor. The REPL's WASI host closes an open descriptor with `SUCCESS` (see
/// `fd_close` in `web/public/wasi.js`), so the program sees the result the close gives later.
pub fn fdClose(context: os.Context, fd: u64) os.Error!wasi.errno_t {
    const files = &context.process.files;
    const descriptor = files.get(fd) orelse return .BADF;
    const host_fd = switch (descriptor) {
        .input, .output, .preopen => {
            files.remove(fd);
            return .SUCCESS;
        },
        .host => |host_fd| host_fd,
    };
    if (!files.foundOpen(fd)) {
        files.remove(fd);
        return wasi.fd_close(host_fd);
    }

    try files.closes_deferred.ensureUnusedCapacity(context.memory.gpa, 1);
    files.deferClose(fd, host_fd);
    return .SUCCESS;
}

/// `fd_seek(fd, offset, whence, newoffset)`. A pipe can't seek.
pub fn fdSeek(
    context: os.Context,
    fd: u64,
    offset: u64,
    whence: u64,
    newoffset: u64,
) os.Error!wasi.errno_t {
    const host_fd = switch (seekable(context, fd)) {
        .host => |host| host,
        .returned => |errno| return errno,
    };
    const whence_bits: u8 = @truncate(whence);
    const host_whence = std.enums.fromInt(wasi.whence_t, whence_bits) orelse return .INVAL;

    var position: wasi.filesize_t = 0;
    const errno = wasi.fd_seek(host_fd, @bitCast(offset), host_whence, &position);
    if (errno != .SUCCESS) return errno;
    if (!try os.userWrite(context, newoffset, std.mem.asBytes(&position))) return .FAULT;
    return .SUCCESS;
}

/// `fd_tell(fd, newoffset)`. A pipe doesn't have a position.
pub fn fdTell(context: os.Context, fd: u64, newoffset: u64) os.Error!wasi.errno_t {
    const host_fd = switch (seekable(context, fd)) {
        .host => |host| host,
        .returned => |errno| return errno,
    };
    var position: wasi.filesize_t = 0;
    const errno = wasi.fd_tell(host_fd, &position);
    if (errno != .SUCCESS) return errno;
    if (!try os.userWrite(context, newoffset, std.mem.asBytes(&position))) return .FAULT;
    return .SUCCESS;
}

/// `fd_fdstat_get(fd, buf)`. Standard input, output and error are pipes, and WASI doesn't have a
/// file type for a pipe, so their type is unknown; standard input can be read and polled, and
/// standard output and error written and polled.
pub fn fdFdstatGet(context: os.Context, fd: u64, buf: u64) os.Error!wasi.errno_t {
    const descriptor = context.process.files.get(fd) orelse return .BADF;
    // ? The struct is extern, so zeroing it first gives its padding defined bytes.
    var stat = std.mem.zeroes(wasi.fdstat_t);
    switch (descriptor) {
        .input, .output => {
            stat.fs_filetype = .UNKNOWN;
            stat.fs_rights_base = .{
                .FD_READ = descriptor == .input,
                .FD_WRITE = descriptor == .output,
                .POLL_FD_READWRITE = true,
            };
        },
        .host, .preopen => |host_fd| {
            const errno = wasi.fd_fdstat_get(host_fd, &stat);
            if (errno != .SUCCESS) return errno;
        },
    }
    if (!try os.userWrite(context, buf, std.mem.asBytes(&stat))) return .FAULT;
    return .SUCCESS;
}

/// `fd_filestat_get(fd, buf)`. A pipe's status is of unknown type, and empty.
pub fn fdFilestatGet(context: os.Context, fd: u64, buf: u64) os.Error!wasi.errno_t {
    const descriptor = context.process.files.get(fd) orelse return .BADF;
    var stat = std.mem.zeroes(wasi.filestat_t);
    switch (descriptor) {
        .input, .output => stat.filetype = .UNKNOWN,
        .host, .preopen => |host_fd| {
            const errno = wasi.fd_filestat_get(host_fd, &stat);
            if (errno != .SUCCESS) return errno;
        },
    }
    if (!try os.userWrite(context, buf, std.mem.asBytes(&stat))) return .FAULT;
    return .SUCCESS;
}

/// `path_filestat_get(fd, flags, path, path_len, buf)`, forwarded.
pub fn pathFilestatGet(
    context: os.Context,
    fd: u64,
    flags: u64,
    path: u64,
    path_len: u64,
    buf: u64,
) os.Error!wasi.errno_t {
    const host_fd = switch (directory(context, fd)) {
        .host => |host| host,
        .returned => |errno| return errno,
    };
    const path_bytes = try os.userBytes(context, path, path_len) orelse return .FAULT;
    const lookup: wasi.lookupflags_t = @bitCast(@as(u32, @truncate(flags)));

    var stat = std.mem.zeroes(wasi.filestat_t);
    const errno = wasi.path_filestat_get(host_fd, lookup, path_bytes.ptr, path_bytes.len, &stat);
    if (errno != .SUCCESS) return errno;
    if (!try os.userWrite(context, buf, std.mem.asBytes(&stat))) return .FAULT;
    return .SUCCESS;
}

/// The arguments of `path_open` as the program passes them, as words.
pub const PathOpen = struct {
    dirfd: u64,
    dirflags: u64,
    path: u64,
    path_len: u64,
    oflags: u64,
    fs_rights_base: u64,
    fs_rights_inheriting: u64,
    fs_flags: u64,
    fd: u64,
};

/// `path_open(dirfd, dirflags, path, path_len, oflags, fs_rights_base, fs_rights_inheriting,
/// fs_flags, fd)`, forwarded: the file the host opens takes the program's lowest free descriptor,
/// which goes at `fd`.
pub fn pathOpen(context: os.Context, arguments: PathOpen) os.Error!wasi.errno_t {
    const host_dirfd = switch (directory(context, arguments.dirfd)) {
        .host => |host| host,
        .returned => |errno| return errno,
    };
    const path = try os.userBytes(context, arguments.path, arguments.path_len) orelse return .FAULT;

    var host_fd: wasi.fd_t = undefined;
    const errno = wasi.path_open(
        host_dirfd,
        @bitCast(@as(u32, @truncate(arguments.dirflags))),
        path.ptr,
        path.len,
        @bitCast(@as(u16, @truncate(arguments.oflags))),
        @bitCast(arguments.fs_rights_base),
        @bitCast(arguments.fs_rights_inheriting),
        @bitCast(@as(u16, @truncate(arguments.fs_flags))),
        &host_fd,
    );
    if (errno != .SUCCESS) return errno;

    // ? The REPL opened the host descriptor for this open alone, so a failure closes it.
    const fd: wasi.fd_t = @intCast(context.process.files.add(.{ .host = host_fd }) orelse {
        _ = wasi.fd_close(host_fd);
        return .MFILE;
    });
    if (!try os.userWrite(context, arguments.fd, std.mem.asBytes(&fd))) {
        context.process.files.remove(@intCast(fd));
        _ = wasi.fd_close(host_fd);
        return .FAULT;
    }
    return .SUCCESS;
}

/// `fd_readdir(fd, buf, buf_len, cookie, bufused)`, forwarded. A pipe isn't a directory.
pub fn fdReaddir(
    context: os.Context,
    fd: u64,
    buf: u64,
    buf_len: u64,
    cookie: u64,
    bufused: u64,
) os.Error!wasi.errno_t {
    const host_fd = switch (directory(context, fd)) {
        .host => |host| host,
        .returned => |errno| return errno,
    };
    const buffer = try os.hostReadBuffer(context, buf, buf_len) orelse return .FAULT;
    defer context.memory.gpa.free(buffer);
    var used: usize = 0;
    const errno = wasi.fd_readdir(host_fd, buffer.ptr, buffer.len, cookie, &used);
    if (errno != .SUCCESS) return errno;
    try os.copyHostRead(context, buf, buffer[0..used]);
    if (!try os.userWrite(context, bufused, std.mem.asBytes(&used))) return .FAULT;
    return .SUCCESS;
}

/// `fd_prestat_get(fd, buf)`, forwarded: the program's preopened directories are the REPL's.
pub fn fdPrestatGet(context: os.Context, fd: u64, buf: u64) os.Error!wasi.errno_t {
    const host_fd = switch (directory(context, fd)) {
        .host => |host| host,
        .returned => |errno| return errno,
    };
    var prestat: wasi.prestat_t = undefined;
    const errno = wasi.fd_prestat_get(host_fd, &prestat);
    if (errno != .SUCCESS) return errno;
    if (!try os.userWrite(context, buf, std.mem.asBytes(&prestat))) return .FAULT;
    return .SUCCESS;
}

/// `fd_prestat_dir_name(fd, path, path_len)`, forwarded.
pub fn fdPrestatDirName(
    context: os.Context,
    fd: u64,
    path: u64,
    path_len: u64,
) os.Error!wasi.errno_t {
    const host_fd = switch (directory(context, fd)) {
        .host => |host| host,
        .returned => |errno| return errno,
    };
    const buffer = try os.hostReadBuffer(context, path, path_len) orelse return .FAULT;
    defer context.memory.gpa.free(buffer);
    const errno = wasi.fd_prestat_dir_name(host_fd, buffer.ptr, buffer.len);
    if (errno != .SUCCESS) return errno;
    try os.copyHostRead(context, path, buffer);
    return .SUCCESS;
}

/// The host descriptor a positional call on `fd` goes to. A pipe doesn't have a position.
fn seekable(context: os.Context, fd: u64) Translated {
    const descriptor = context.process.files.get(fd) orelse return .{ .returned = .BADF };
    return switch (descriptor) {
        .input, .output => .{ .returned = .SPIPE },
        .host, .preopen => |host_fd| .{ .host = host_fd },
    };
}

/// The host directory descriptor a call on the program's `fd` goes to. A pipe isn't a directory.
fn directory(context: os.Context, fd: u64) Translated {
    const descriptor = context.process.files.get(fd) orelse return .{ .returned = .BADF };
    return switch (descriptor) {
        .input, .output => .{ .returned = .NOTDIR },
        .host, .preopen => |host_fd| .{ .host = host_fd },
    };
}
