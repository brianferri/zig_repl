//! The program's file descriptor table. Standard input, output and error are pipes whose other
//! ends are the session's; every other descriptor stands for a descriptor of the REPL's own
//! process, which the program's file system calls are forwarded through (see `os.linux.files`).
//! The program numbers its descriptors itself, so it reaches only the host descriptors it opened,
//! never the REPL's own.

const std = @import("std");

const Files = @This();

descriptors: [descriptors_max]?Descriptor = initial,
/// The table as the running line found it, which a failed run puts back (see
/// `os.Process.endRun`).
descriptors_before_run: [descriptors_max]?Descriptor = initial,
/// The files the running line closed that it found open, whose host descriptors close when the
/// run ends: a failed run puts each back at its descriptor, and a successful one closes it.
closes_deferred: std.ArrayList(DeferredClose) = .empty,

/// The most descriptors a process has open at once: the soft limit Linux gives a process by default
/// (`RLIMIT_NOFILE`). Past it, opening a file fails.
pub const descriptors_max = 1024;

/// What a descriptor stands for.
pub const Descriptor = union(enum) {
    /// Standard input: a pipe the session never writes to.
    input,
    /// Standard output or standard error: a pipe the session reads.
    output,
    /// A descriptor the program opened, standing for one the REPL opened for it.
    host: std.Io.File.Handle,
    /// One of the REPL's own preopened directories, at the same number (see `os.Process.reset`).
    /// Closing it closes only the program's descriptor: the REPL still reaches its files through
    /// the host's.
    preopen: std.Io.File.Handle,
};

/// A file the running line closed at descriptor `fd`, open on the host descriptor `host` until the
/// run ends.
pub const DeferredClose = struct {
    fd: u32,
    host: std.Io.File.Handle,
};

/// A new process's descriptors: standard input, output and error.
pub const initial: [descriptors_max]?Descriptor = descriptors: {
    var descriptors: [descriptors_max]?Descriptor = @splat(null);
    descriptors[0] = .input;
    descriptors[1] = .output;
    descriptors[2] = .output;
    break :descriptors descriptors;
};

pub fn deinit(files: *Files, gpa: std.mem.Allocator) void {
    files.closes_deferred.deinit(gpa);
}

/// What descriptor `fd` stands for, or null when it isn't open.
pub fn get(files: *const Files, fd: u64) ?Descriptor {
    if (fd >= descriptors_max) return null;
    return files.descriptors[@intCast(fd)];
}

/// Opens `descriptor` at the lowest descriptor free, as the kernel numbers a new descriptor, and
/// returns it, or null when the table is full.
pub fn add(files: *Files, descriptor: Descriptor) ?u32 {
    for (&files.descriptors, 0..) |*slot, fd| {
        if (slot.* != null) continue;
        slot.* = descriptor;
        return @intCast(fd);
    }
    return null;
}

/// Closes the open descriptor `fd` in the table.
pub fn remove(files: *Files, fd: u64) void {
    std.debug.assert(files.get(fd) != null);
    files.descriptors[@intCast(fd)] = null;
}

/// Whether the open descriptor `fd` is the one the running line found there, which a failed run
/// puts back.
pub fn foundOpen(files: *const Files, fd: u64) bool {
    const descriptor = files.get(fd).?;
    const found = files.descriptors_before_run[@intCast(fd)] orelse return false;
    return std.meta.eql(found, descriptor);
}

/// Closes the descriptor `fd`, which the running line found open, and defers closing its file,
/// open on the host descriptor `host`, until the run ends (see `closes_deferred`). The caller
/// reserved room for it in `closes_deferred`.
pub fn deferClose(files: *Files, fd: u64, host: std.Io.File.Handle) void {
    std.debug.assert(files.foundOpen(fd));
    files.remove(fd);
    files.closes_deferred.appendAssumeCapacity(.{ .fd = @intCast(fd), .host = host });
}

/// Starts a line's run, which a failed run puts the table back to.
pub fn startRun(files: *Files) void {
    files.descriptors_before_run = files.descriptors;
    std.debug.assert(files.closes_deferred.items.len == 0);
}
