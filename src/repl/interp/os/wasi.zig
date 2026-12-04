//! WASI preview 1 functions as the interpreter services them (see `os`). The program calls them as
//! external functions of the `wasi_snapshot_preview1` module (see `std.os.wasi`); each takes its
//! arguments as words and returns an error number (see `std.os.wasi.errno_t`). A call the
//! interpreter can't serve the way a WASI host does fails with `error.Unsupported`.
//!
//! The descriptor calls live in `files`. The types come from `std.os.wasi`, which describes the
//! host; a session's target is the host (see `Session.standUp`), so they describe the target too.

const std = @import("std");
const os = @import("../os.zig");

const wasi = std.os.wasi;

pub const files = @import("wasi/files.zig");

/// The module WASI preview 1's functions are imported from.
pub const module = "wasi_snapshot_preview1";

/// The functions the interpreter provides, named as the module exports them.
const Function = enum {
    fd_close,
    fd_fdstat_get,
    fd_filestat_get,
    fd_prestat_dir_name,
    fd_prestat_get,
    fd_pread,
    fd_pwrite,
    fd_read,
    fd_readdir,
    fd_seek,
    fd_tell,
    fd_write,
    path_filestat_get,
    path_open,
    proc_exit,
};

/// WASI preview 1's interface as the interpreter emulates it.
pub const host: os.Host = .{
    .State = struct {},
    .Signal = null,
    .Syscall = null,
    .exitStatusName = null,
    .assembly = assembly,
    .call = call,
    .fault = fault,
    .hostClose = hostClose,
    .addPreopens = files.addPreopens,
    .takeHandler = null,
    .endHandler = null,
};

/// WASI reaches its host through imported functions alone, so all assembly stops the run.
fn assembly(
    context: os.Context,
    source: []const u8,
    outputs: []const []const u8,
    inputs: []const os.Operand,
) os.Error!u64 {
    _ = outputs;
    _ = inputs;
    return os.stopAssembly(context, source);
}

/// Calls the function `name` of `library` with `arguments`, and returns the word it returns. The
/// functions provided are WASI's, of `module`; any other stops the run.
fn call(
    context: os.Context,
    library: ?[]const u8,
    name: []const u8,
    arguments: []const u64,
) os.Error!u64 {
    const library_name = library orelse return os.stopFunction(context, name);
    if (!std.mem.eql(u8, library_name, module)) return os.stopFunction(context, name);
    const function = std.meta.stringToEnum(Function, name) orelse {
        return os.stopFunction(context, name);
    };
    if (arguments.len != argumentCount(function)) return os.stopFunction(context, name);
    const args = arguments;
    const result: wasi.errno_t = switch (function) {
        .fd_close => try files.fdClose(context, args[0]),
        .fd_fdstat_get => try files.fdFdstatGet(context, args[0], args[1]),
        .fd_filestat_get => try files.fdFilestatGet(context, args[0], args[1]),
        .fd_prestat_dir_name => try files.fdPrestatDirName(context, args[0], args[1], args[2]),
        .fd_prestat_get => try files.fdPrestatGet(context, args[0], args[1]),
        .fd_pread => try files.fdRead(context, args[0], args[1], args[2], args[3], args[4]),
        .fd_pwrite => try files.fdPwrite(context, args[0], args[1], args[2], args[3], args[4]),
        .fd_read => try files.fdRead(context, args[0], args[1], args[2], null, args[3]),
        .fd_readdir => try files.fdReaddir(context, args[0], args[1], args[2], args[3], args[4]),
        .fd_seek => try files.fdSeek(context, args[0], args[1], args[2], args[3]),
        .fd_tell => try files.fdTell(context, args[0], args[1]),
        .fd_write => try files.fdWrite(context, args[0], args[1], args[2], args[3]),
        .path_filestat_get => try files.pathFilestatGet(
            context,
            args[0],
            args[1],
            args[2],
            args[3],
            args[4],
        ),
        .path_open => try files.pathOpen(context, .{
            .dirfd = args[0],
            .dirflags = args[1],
            .path = args[2],
            .path_len = args[3],
            .oflags = args[4],
            .fs_rights_base = args[5],
            .fs_rights_inheriting = args[6],
            .fs_flags = args[7],
            .fd = args[8],
        }),
        .proc_exit => return procExit(context, args[0]),
    };
    return @backingInt(result);
}

/// How many arguments `function` takes, as `std.os.wasi` declares it.
fn argumentCount(function: Function) usize {
    return switch (function) {
        .proc_exit, .fd_close => 1,
        .fd_fdstat_get, .fd_filestat_get, .fd_prestat_get, .fd_tell => 2,
        .fd_prestat_dir_name => 3,
        .fd_read, .fd_seek, .fd_write => 4,
        .fd_pread, .fd_pwrite, .fd_readdir, .path_filestat_get => 5,
        .path_open => 9,
    };
}

/// `proc_exit(rval)`: the program's process ends, and so does the run.
fn procExit(context: os.Context, rval: u64) os.Error {
    context.process.stop = .{ .exited = @truncate(rval) };
    return error.Terminated;
}

/// A wasm engine traps at each `kind`.
fn fault(context: os.Context, kind: os.Fault) os.Error {
    _ = context;
    _ = kind;
    return error.Trap;
}

fn hostClose(host_fd: std.Io.File.Handle) void {
    _ = wasi.fd_close(host_fd);
}
