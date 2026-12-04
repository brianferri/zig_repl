//! TTY frontend: the interactive REPL over the `terminal/` stack. Owns the IO surface, live
//! terminal, prompt theme, and run loop over a `*Session` it does not own.

const std = @import("std");
const assert = std.debug.assert;

const core = @import("repl");
const Session = core.Session;
const eval = core.eval;
const renderValue = core.render.Value.render;
const LineEditor = @import("editor").LineEditor;
const Terminal = @import("terminal").Terminal;
const Theme = @import("editor").Theme;
const Commands = @import("../native.zig").commands;

const Repl = @This();

const input_buffer_bytes = core.front.InputShape.input_bytes_max;
const output_buffer_bytes: u32 = 4096;

session: *Session,
io: std.Io,
stdin_file: std.Io.File,
stdout_file: std.Io.File,
/// True when stdin is a terminal, which echoes via the kernel's line discipline; piped stdin does
/// not, so the REPL mirrors each line itself (see `echoInput`).
is_interactive: bool,
/// A preference; the terminal's color capability decides how much shows.
/// Repoint to switch themes at runtime.
theme: *const Theme,
/// The live terminal while interactive; null in cooked/piped mode.
terminal: ?*Terminal,
should_quit: bool,

pub fn init(session: *Session, io: std.Io) std.Io.Cancelable!Repl {
    assert(@intFromPtr(io.vtable) != 0);
    assert(@intFromPtr(io.userdata) != 0);

    const stdin_file = std.Io.File.stdin();
    const is_interactive = try stdin_file.isTty(io);

    return .{
        .session = session,
        .io = io,
        .stdin_file = stdin_file,
        .stdout_file = std.Io.File.stdout(),
        .is_interactive = is_interactive,
        .theme = Theme.default,
        .terminal = null,
        .should_quit = false,
    };
}

pub fn run(repl: *Repl, environ: *const std.process.Environ.Map) !void {
    assert(@intFromPtr(repl.session) != 0);

    var input_buffer: [input_buffer_bytes]u8 = undefined;
    var output_buffer: [output_buffer_bytes]u8 = undefined;
    var stdin_reader = std.Io.File.Reader.initStreaming(repl.stdin_file, repl.io, &input_buffer);
    var stdout_writer = std.Io.File.Writer.initStreaming(repl.stdout_file, repl.io, &output_buffer);
    const stdin = &stdin_reader.interface;
    const stdout = &stdout_writer.interface;

    if (repl.is_interactive) return repl.runInteractive(stdout, environ);
    return repl.runCooked(stdin, stdout);
}

fn runInteractive(
    repl: *Repl,
    stdout: *std.Io.Writer,
    environ: *const std.process.Environ.Map,
) !void {
    // ? A `var` local so `readEvent` can take a mutable `&terminal`.
    var terminal = Terminal.init(
        repl.session.gpa,
        repl.io,
        stdout,
        environ,
        input_buffer_bytes,
    ) catch |err| {
        try stdout.print(
            "raw-mode terminal unavailable ({s}); using cooked mode\n",
            .{@errorName(err)},
        );
        try stdout.flush();
        var input_buffer: [input_buffer_bytes]u8 = undefined;
        var stdin_reader = std.Io.File.Reader.initStreaming(
            repl.stdin_file,
            repl.io,
            &input_buffer,
        );
        return repl.runCooked(&stdin_reader.interface, stdout);
    };
    repl.terminal = &terminal;
    defer {
        repl.terminal = null;
        terminal.deinit();
    }

    var editor = LineEditor.init(repl.session.gpa, stdout, input_buffer_bytes);
    defer editor.deinit();

    while (!repl.should_quit) {
        const line = try editor.readLine(terminal.device(), repl.theme) orelse break;
        if (line.len == 0) continue;
        try repl.dispatch(line, stdout);
    }
    try stdout.flush();
}

fn runCooked(repl: *Repl, stdin: *std.Io.Reader, stdout: *std.Io.Writer) !void {
    while (!repl.should_quit) {
        // ? Cooked mode doesn't have a Terminal or its color level, so the prompt stays uncolored.
        try repl.theme.primary.write(stdout, .none);
        try stdout.flush();
        const maybe_line = stdin.takeDelimiter('\n') catch |err| switch (err) {
            error.StreamTooLong => {
                try stdout.writeAll("input too long; line dropped\n");
                continue;
            },
            error.ReadFailed => return err,
        };
        const line = maybe_line orelse break;
        try echoInput(repl.is_interactive, line, stdout);
        try repl.dispatch(line, stdout);
    }
    try stdout.flush();
}

/// Interactive stdin already echoes via the kernel's line discipline; piped stdin does not,
/// so mirror it here.
fn echoInput(is_interactive: bool, line: []const u8, writer: *std.Io.Writer) !void {
    if (is_interactive) return;
    try writer.print("{s}\n", .{line});
}

fn dispatch(repl: *Repl, raw_line: []const u8, stdout: *std.Io.Writer) !void {
    assert(@intFromPtr(repl.session) != 0);
    assert(raw_line.len <= input_buffer_bytes);
    const trimmed = std.mem.trim(u8, raw_line, " \t\r");
    if (trimmed.len == 0) return;
    const outcome = if (trimmed[0] != ':')
        repl.evaluate(trimmed, stdout)
    else
        Commands.dispatch(repl, trimmed[1..], stdout);
    // ? A line that fails inside the REPL is reported and the prompt goes on; only a broken
    // stdout ends the loop.
    outcome catch |err| switch (err) {
        error.WriteFailed => return error.WriteFailed,
        else => {
            try stdout.print("internal error: {t}\n", .{err});
            try stdout.flush();
        },
    };
}

fn evaluate(repl: *Repl, input: []const u8, stdout: *std.Io.Writer) !void {
    assert(input.len > 0);
    assert(input.len <= input_buffer_bytes);
    // ? A rejected line's reason is already written, and it doesn't have a value to render.
    const result = eval.report(repl.session, input, stdout) catch |err| switch (err) {
        error.AnalysisFailed => null,
        else => |other| return other,
    };
    if (result) |value| {
        try renderValue(value, repl.session.zcu(), stdout);
        try stdout.writeByte('\n');
    }
    try stdout.flush();
}

test "echoInput: interactive mode writes nothing (repl echoes via line discipline)" {
    var buf: [64]u8 = undefined;
    var writer = std.Io.Writer.fixed(&buf);
    try echoInput(true, "1 + 2", &writer);
    try std.testing.expectEqual(@as(usize, 0), writer.end);
}

test "echoInput: piped mode mirrors the line with a trailing newline" {
    var buf: [64]u8 = undefined;
    var writer = std.Io.Writer.fixed(&buf);
    try echoInput(false, "1 + 2", &writer);
    try std.testing.expectEqualStrings("1 + 2\n", buf[0..writer.end]);
}
