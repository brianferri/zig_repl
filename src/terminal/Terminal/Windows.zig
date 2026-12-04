//! Windows console backend: puts the console in virtual-terminal mode so the Parser / Protocol
//! layers see the same ANSI stream they do on POSIX. The standard handles come from the process
//! parameters (see `std.os.windows.peb`), and every console request goes to the console driver
//! through ntdll, as `std.Io.Threaded` sends its own (see `std.os.windows.CONSOLE.USER_IO`).
//!
//! Raw mode turns processed input off, so Ctrl+C reaches the editor as a byte. A console control
//! event that ends the process, such as Ctrl+Break, leaves the console in raw mode: the handler
//! that would restore it registers through kernel32 alone.
//!
//! Single-instance, as `Posix` is: `init` fails with `error.AlreadyLive` while one is live.

const std = @import("std");
const assert = std.debug.assert;
const windows = std.os.windows;
const USER_IO = windows.CONSOLE.USER_IO;

const Windows = @This();

pub const Error = error{
    AlreadyLive,
    GetConsoleModeFailed,
    SetConsoleModeFailed,
    GetConsoleCodePageFailed,
} || std.Io.File.ReadStreamingError || std.Io.Cancelable;

const ENABLE_PROCESSED_INPUT: windows.DWORD = 0x0001;
const ENABLE_LINE_INPUT: windows.DWORD = 0x0002;
const ENABLE_ECHO_INPUT: windows.DWORD = 0x0004;
const ENABLE_VIRTUAL_TERMINAL_INPUT: windows.DWORD = 0x0200;
const ENABLE_PROCESSED_OUTPUT: windows.DWORD = 0x0001;

const CP_UTF8: windows.UINT = 65001;

/// Half a second, as `Posix`'s probe phase waits, in the form an NT wait takes a relative
/// interval: negative, in 100-nanosecond units.
const probe_timeout: windows.LARGE_INTEGER = -500 * std.time.ns_per_ms / 100;

var live: bool = false;

io: std.Io,
stdin: std.Io.File,
stdout: std.Io.File,
original_input_mode: windows.DWORD,
original_output_mode: windows.DWORD,
original_input_codepage: windows.UINT,
original_output_codepage: windows.UINT,
/// Set in the probe phase, where a read waits at most `probe_timeout` for input.
probing: bool,

pub fn init(_: std.mem.Allocator, io: std.Io) Error!Windows {
    if (live) return error.AlreadyLive;

    const parameters = windows.peb().ProcessParameters;
    const flags: std.Io.File.Flags = .{ .nonblocking = false };
    const stdin: std.Io.File = .{ .handle = parameters.hStdInput, .flags = flags };
    const stdout: std.Io.File = .{ .handle = parameters.hStdOutput, .flags = flags };
    const input_mode = try consoleMode(io, stdin);
    const output_mode = try consoleMode(io, stdout);
    var get_input_codepage = USER_IO.GET_CP(.Input);
    if (try get_input_codepage.operate(io, null) != .SUCCESS) {
        return error.GetConsoleCodePageFailed;
    }
    var get_output_codepage = USER_IO.GET_CP(.Output);
    if (try get_output_codepage.operate(io, null) != .SUCCESS) {
        return error.GetConsoleCodePageFailed;
    }

    live = true;
    return .{
        .io = io,
        .stdin = stdin,
        .stdout = stdout,
        .original_input_mode = input_mode,
        .original_output_mode = output_mode,
        .original_input_codepage = get_input_codepage.Data.CodePage,
        .original_output_codepage = get_output_codepage.Data.CodePage,
        .probing = false,
    };
}

pub fn deinit(self: *Windows, _: std.mem.Allocator) void {
    self.restore();
    self.* = undefined;
}

/// Both phases set identical mode bits; `phase` decides how long a read waits (see `read`).
pub fn setRawMode(self: *Windows, comptime phase: enum { probe, interactive }) Error!void {
    assert(live);
    self.probing = phase == .probe;

    const new_input = (self.original_input_mode &
        ~(ENABLE_PROCESSED_INPUT | ENABLE_LINE_INPUT | ENABLE_ECHO_INPUT)) |
        ENABLE_VIRTUAL_TERMINAL_INPUT;
    try setConsoleMode(self.io, self.stdin, new_input);

    const new_output = self.original_output_mode |
        ENABLE_PROCESSED_OUTPUT |
        windows.ENABLE_VIRTUAL_TERMINAL_PROCESSING;
    try setConsoleMode(self.io, self.stdout, new_output);

    // UTF-8 both ways: renderers emit multibyte sequences, and typed characters arrive as the
    // UTF-8 the parser decodes.
    var set_input_codepage = USER_IO.SET_CP(.Input, CP_UTF8);
    _ = try set_input_codepage.operate(self.io, null);
    var set_output_codepage = USER_IO.SET_CP(.Output, CP_UTF8);
    _ = try set_output_codepage.operate(self.io, null);
}

/// Puts the console's modes and code page back as `init` found them, once.
pub fn restore(self: *Windows) void {
    if (!live) return;
    live = false;
    // A panic on the cleanup path would strand the console in raw mode, so failures are
    // swallowed, as `Posix.restore` does.
    setConsoleMode(self.io, self.stdin, self.original_input_mode) catch {};
    setConsoleMode(self.io, self.stdout, self.original_output_mode) catch {};
    var set_input_codepage = USER_IO.SET_CP(.Input, self.original_input_codepage);
    _ = set_input_codepage.operate(self.io, null) catch {};
    var set_output_codepage = USER_IO.SET_CP(.Output, self.original_output_codepage);
    _ = set_output_codepage.operate(self.io, null) catch {};
}

/// Reads what the console sent. In the probe phase a read returns 0 bytes when the console is
/// silent for `probe_timeout`, as `Posix.read` does.
pub fn read(self: *Windows, buf: []u8) Error!usize {
    assert(buf.len > 0);
    if (self.probing) {
        // ? The console input handle is signaled while its input buffer contains records, so a
        // record the read skips, such as a focus change, leaves the read waiting for a key.
        const handle = self.stdin.handle;
        const status = windows.ntdll.NtWaitForSingleObject(handle, .FALSE, &probe_timeout);
        switch (status) {
            windows.NTSTATUS.WAIT_0 => {},
            .TIMEOUT => return 0,
            else => return windows.unexpectedStatus(status),
        }
    }
    return self.stdin.readStreaming(self.io, &.{buf});
}

fn consoleMode(io: std.Io, file: std.Io.File) Error!windows.DWORD {
    var get_mode = USER_IO.GET_MODE;
    if (try get_mode.operate(io, file) != .SUCCESS) return error.GetConsoleModeFailed;
    return get_mode.Data;
}

fn setConsoleMode(io: std.Io, file: std.Io.File, mode: windows.DWORD) Error!void {
    var set_mode = USER_IO.SET_MODE(mode);
    if (try set_mode.operate(io, file) != .SUCCESS) return error.SetConsoleModeFailed;
}
