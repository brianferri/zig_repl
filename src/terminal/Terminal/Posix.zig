//! POSIX terminal backend. Owns `/dev/tty`, drives termios for raw mode, and
//! installs SIGINT/SIGTERM/SIGHUP handlers that restore cooked mode before the process dies.
//!
//! Single-instance: termios save state and prior signal handlers live in
//! file-local statics because POSIX signal handlers carry no userdata; `init`
//! enforces this with the `live` flag (`error.AlreadyLive` otherwise).

const std = @import("std");
const assert = std.debug.assert;
const posix = std.posix;

const Posix = @This();

pub const Error = error{AlreadyLive} ||
    std.Io.File.OpenError ||
    posix.TermiosSetError ||
    posix.ReadError;

const probe_timeout_dsecs: u8 = 5;

const vmin_index = @backingInt(posix.V.MIN);
const vtime_index = @backingInt(posix.V.TIME);

/// File-local because signal handlers carry no userdata; only one backend lives at a time.
var saved_termios: ?posix.termios = null;
var saved_termios_fd: posix.fd_t = 0;
var prior_sigint: posix.Sigaction = undefined;
var prior_sigterm: posix.Sigaction = undefined;
var prior_sighup: posix.Sigaction = undefined;
var live: bool = false;

io: std.Io,
tty: std.Io.File,
original: posix.termios,
signals_installed: bool,

pub fn init(_: std.mem.Allocator, io: std.Io) Error!Posix {
    if (live) return error.AlreadyLive;
    assert(saved_termios == null);

    const tty = try std.Io.Dir.openFileAbsolute(io, "/dev/tty", .{ .mode = .read_write });
    errdefer tty.close(io);

    const original = try posix.tcgetattr(tty.handle);

    saved_termios = original;
    saved_termios_fd = tty.handle;
    live = true;
    installSignalHandlers();

    return .{
        .io = io,
        .tty = tty,
        .original = original,
        .signals_installed = true,
    };
}

pub fn deinit(self: *Posix, _: std.mem.Allocator) void {
    self.restore();
    self.tty.close(self.io);
    self.* = undefined;
}

pub fn setRawMode(self: *Posix, comptime phase: enum { probe, interactive }) Error!void {
    assert(live);
    var raw = self.original;
    clearCookedFlags(&raw);
    switch (phase) {
        .probe => {
            raw.cc[vmin_index] = 0;
            raw.cc[vtime_index] = probe_timeout_dsecs;
        },
        .interactive => {
            raw.cc[vmin_index] = 1;
            raw.cc[vtime_index] = 0;
        },
    }
    try posix.tcsetattr(self.tty.handle, .FLUSH, raw);
}

pub fn restore(self: *Posix) void {
    if (saved_termios) |orig| {
        // A cleanup-path panic would strand the shell in raw mode with no
        // diagnostic; swallow instead.
        posix.tcsetattr(saved_termios_fd, .NOW, orig) catch {};
        saved_termios = null;
    }
    if (self.signals_installed) {
        restoreSignalHandlers();
        self.signals_installed = false;
    }
    live = false;
}

/// Reads what the terminal sent. In the probe phase a read returns 0 bytes when the terminal is
/// silent for the probe's timeout (see `setRawMode`).
pub fn read(self: *Posix, buf: []u8) Error!usize {
    assert(buf.len > 0);
    return posix.read(self.tty.handle, buf);
}

fn clearCookedFlags(raw: *posix.termios) void {
    raw.iflag.IGNBRK = false;
    raw.iflag.BRKINT = false;
    raw.iflag.PARMRK = false;
    raw.iflag.INLCR = false;
    raw.iflag.IGNCR = false;
    raw.iflag.ICRNL = false;
    raw.iflag.INPCK = false;
    raw.iflag.ISTRIP = false;
    raw.iflag.IXON = false;
    // OPOST stays ON so the kernel's ONLCR still translates `\n` to `\r\n`;
    // raw input and raw output are independent, and writers emit bare `\n`.
    raw.oflag.OPOST = true;
    raw.lflag.ECHO = false;
    raw.lflag.ECHONL = false;
    raw.lflag.ICANON = false;
    raw.lflag.IEXTEN = false;
    raw.lflag.ISIG = false;
    raw.cflag.PARENB = false;
    raw.cflag.CSIZE = .CS8;
}

fn installSignalHandlers() void {
    var act: posix.Sigaction = .{
        .handler = .{ .handler = onTerminationSignal },
        .mask = posix.sigemptyset(),
        .flags = 0,
    };
    posix.sigaction(posix.SIG.INT, &act, &prior_sigint);
    posix.sigaction(posix.SIG.TERM, &act, &prior_sigterm);
    posix.sigaction(posix.SIG.HUP, &act, &prior_sighup);
}

fn restoreSignalHandlers() void {
    posix.sigaction(posix.SIG.INT, &prior_sigint, null);
    posix.sigaction(posix.SIG.TERM, &prior_sigterm, null);
    posix.sigaction(posix.SIG.HUP, &prior_sighup, null);
}

/// Restores cooked mode and the handler the process had before, then raises `sig` again, so the
/// process ends by the signal as its parent expects. The raised signal stays blocked until this
/// handler returns, and then the prior handler takes it.
fn onTerminationSignal(sig: posix.SIG) callconv(.c) void {
    // ? A handler the signal ends the process after has nobody to report a failure to.
    if (saved_termios) |orig| posix.tcsetattr(saved_termios_fd, .NOW, orig) catch {};
    restoreSignalHandlers();
    posix.raise(sig) catch {};
}
