//! The intrinsic runtime services (`Io` and heap allocator), lowered and evaluated by the interpreter so
//! their overrides can reference the externs the interpreter supplies; unoverridden `Io` slots reuse
//! `Io.failing`.

const std = @import("std");
const Io = std.Io;

extern fn __repl_write(fd: i64, ptr: [*]const u8, len: usize) void;
extern fn __repl_now(clock: u32) i64;
// Returns the session file-table index of the opened file, or negative on failure.
extern fn __repl_open(path_ptr: [*]const u8, path_len: usize) i64;
// Returns the byte count read, 0 at end of file, or negative on failure.
extern fn __repl_read(fd: i64, ptr: [*]u8, len: usize) i64;
extern fn __repl_close(fd: i64) void;
// Returns a pointer to `len` fresh bytes, or null on failure.
extern fn __repl_alloc(len: usize, log2_align: u8) ?[*]u8;
extern fn __repl_free(ptr: [*]u8, len: usize) void;

fn handleFromIndex(index: i64) Io.File.Handle {
    return if (Io.File.Handle == void) {} else @intCast(index);
}

fn dirOpenFile(_: ?*anyopaque, _: Io.Dir, sub_path: []const u8, _: Io.Dir.OpenFileOptions) Io.File.OpenError!Io.File {
    const index = __repl_open(sub_path.ptr, sub_path.len);
    if (index < 0) return error.FileNotFound;
    return .{ .handle = handleFromIndex(index), .flags = .{ .nonblocking = false } };
}

// `File.stderr()` references a posix constant absent on freestanding; handle 2 is the posix stderr
// descriptor the interpreter routes on (and the freestanding host Io ignores).
const stderr_file: Io.File = .{
    .handle = if (Io.File.Handle == void) {} else 2,
    .flags = .{ .nonblocking = false },
};

fn handleInt(handle: Io.File.Handle) i64 {
    return if (Io.File.Handle == void) 0 else @intCast(handle);
}

fn emit(fd: i64, bytes: []const u8) void {
    if (bytes.len != 0) __repl_write(fd, bytes.ptr, bytes.len);
}

/// The vectored write shared by streaming and positional writes; the final data slice repeats `splat` times.
fn writeVec(fd: i64, header: []const u8, data: []const []const u8, splat: usize) usize {
    var written: usize = 0;
    emit(fd, header);
    written += header.len;
    if (data.len > 0) {
        for (data[0 .. data.len - 1]) |bytes| {
            emit(fd, bytes);
            written += bytes.len;
        }
        const last = data[data.len - 1];
        var i: usize = 0;
        while (i < splat) : (i += 1) emit(fd, last);
        written += last.len * splat;
    }
    return written;
}

// A stdio stream appends in order, so the positional offset is ignored.
fn fileWritePositional(_: ?*anyopaque, file: Io.File, header: []const u8, data: []const []const u8, splat: usize, offset: u64) Io.File.WritePositionalError!usize {
    _ = offset;
    return writeVec(handleInt(file.handle), header, data, splat);
}

fn operate(_: ?*anyopaque, op: Io.Operation) Io.Cancelable!Io.Operation.Result {
    switch (op) {
        .file_write_streaming => |o| {
            return .{ .file_write_streaming = writeVec(handleInt(o.file.handle), o.header, o.data, o.splat) };
        },
        .file_read_streaming => |o| {
            const fd = handleInt(o.file.handle);
            var read: usize = 0;
            var requested: usize = 0;
            for (o.data) |slice| {
                if (slice.len == 0) continue;
                requested += slice.len;
                const got = __repl_read(fd, slice.ptr, slice.len);
                if (got < 0) return .{ .file_read_streaming = error.InputOutput };
                read += @intCast(got);
                if (@as(usize, @intCast(got)) < slice.len) break;
            }
            // Only a nonzero request that yields nothing is end-of-file; the `FileReadStreaming` contract
            // distinguishes a 0-length read from `error.EndOfStream`.
            if (requested != 0 and read == 0) return .{ .file_read_streaming = error.EndOfStream };
            return .{ .file_read_streaming = read };
        },
        else => return Io.failing.vtable.operate(null, op),
    }
}

fn fileClose(_: ?*anyopaque, files: []const Io.File) void {
    for (files) |file| __repl_close(handleInt(file.handle));
}

fn swapCancelProtection(_: ?*anyopaque, _: Io.CancelProtection) Io.CancelProtection {
    return .unblocked;
}

var buf: [64]u8 = undefined;
var fw: Io.File.Writer = undefined;

fn lockStderr(_: ?*anyopaque, _: ?Io.Terminal.Mode) Io.Cancelable!Io.LockedStderr {
    fw = Io.File.Writer.initStreaming(stderr_file, io, &buf);
    return .{ .file_writer = &fw, .terminal_mode = .no_color };
}
fn unlockStderr(_: ?*anyopaque) void {
    fw.interface.flush() catch {};
}

fn clockNow(_: ?*anyopaque, clock: Io.Clock) Io.Timestamp {
    return .{ .nanoseconds = __repl_now(@backingInt(clock)) };
}

const vtable: Io.VTable = blk: {
    var v = Io.failing.vtable.*;
    v.swapCancelProtection = swapCancelProtection;
    v.lockStderr = lockStderr;
    v.unlockStderr = unlockStderr;
    v.operate = operate;
    v.fileWritePositional = fileWritePositional;
    v.dirOpenFile = dirOpenFile;
    v.fileClose = fileClose;
    v.now = clockNow;
    break :blk v;
};

pub const io: Io = .{ .userdata = null, .vtable = &vtable };

fn allocFn(_: *anyopaque, len: usize, alignment: std.mem.Alignment, _: usize) ?[*]u8 {
    return __repl_alloc(len, @intFromEnum(alignment));
}

// Each request has a distinct backing store, so only a shrink keeps the same base.
fn resizeFn(_: *anyopaque, memory: []u8, _: std.mem.Alignment, new_len: usize, _: usize) bool {
    return new_len <= memory.len;
}

fn remapFn(_: *anyopaque, memory: []u8, _: std.mem.Alignment, new_len: usize, _: usize) ?[*]u8 {
    return if (new_len <= memory.len) memory.ptr else null;
}

fn freeFn(_: *anyopaque, memory: []u8, _: std.mem.Alignment, _: usize) void {
    __repl_free(memory.ptr, memory.len);
}

const alloc_vtable: std.mem.Allocator.VTable = .{
    .alloc = allocFn,
    .resize = resizeFn,
    .remap = remapFn,
    .free = freeFn,
};

pub const allocator: std.mem.Allocator = .{ .ptr = undefined, .vtable = &alloc_vtable };
