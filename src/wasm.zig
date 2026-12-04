//! The browser REPL's wasm entry: an export-driven module over the real compiler.
//!
//! The browser's sessions live across inputs, so the module exports functions the host
//! calls per line; a `_start` loop would exit and free them after one line. The compiler's
//! filesystem is WASI: the host supplies `/lib/std` and `/cache` as preopens through a
//! `wasi_snapshot_preview1` shim, and the environment's files live in `/cache/environment`.
//!
//! The ABI is line-in / text-out through fixed buffers: the host writes an input of up to
//! `replInputBytesMax` bytes into the input buffer, calls an export with its length, then reads the
//! result out of the result buffer. Views into linear memory must be taken after each call, since
//! allocation can grow (and move) memory.
//!
//! Two sessions run side by side: the REPL's, which accumulates every line, and
//! the explorer's, which previews one snippet at a time and is reset before each, so exploring
//! leaves the REPL unchanged.

const std = @import("std");
const repl = @import("repl");
const drivers_wasm = @import("drivers").wasm;

const Session = repl.Session;
const Commands = drivers_wasm.commands;
const assert = std.debug.assert;
const LineInput = drivers_wasm.LineInput;
const Theme = drivers_wasm.Theme;

const gpa = std.heap.wasm_allocator;

const zig_lib = "/lib";
const cache_dir = "/cache";
/// Where the REPL's and the explorer's sessions grow their source files, in the cache directory.
const session_dir = "repl_session";
const explorer_dir = "explorer_session";
/// Where the environment's files live, in the cache directory; the host writes them there.
const environment_dir = "environment";
/// The program `replCompile` emits, in `zig_lib`. A WASI path is relative to a directory
/// descriptor, and the current directory is the first preopen, `/lib` (see `std.Io.Dir.cwd`), so
/// the program sits beside `/lib/std`, outside the cache directory.
const program_name = "out.wasm";

const InputShape = repl.front.InputShape;
const input_bytes_max = InputShape.input_bytes_max;
const result_bytes_max = 256 * 1024;
/// The largest environment file read whole, to check its nesting before a run.
const source_bytes_max: std.Io.Limit = .limited(16 * 1024 * 1024);

var input_buffer: [input_bytes_max]u8 = undefined;
var result_buffer: [result_bytes_max]u8 = undefined;
var result_len: usize = 0;
var session: ?*Session = null;
var explorer: ?*Session = null;

/// The previews the explorer's session runs before a fresh session replaces it. The compiler's
/// intern pool only grows, by about a kibibyte per distinct snippet (measured 2026-11-23), so the
/// replacement bounds the explorer's memory; standing a session up takes about a second.
const explorer_previews_max = 1024;
var explorer_previews: u32 = 0;
var line_input: LineInput = undefined;

/// The address the host writes an input into before calling an export with its length.
export fn replInputPtr() [*]u8 {
    return &input_buffer;
}

/// The input buffer's size in bytes.
export fn replInputBytesMax() usize {
    return input_bytes_max;
}

export fn replResultPtr() [*]const u8 {
    return &result_buffer;
}

export fn replResultLen() usize {
    return result_len;
}

/// Stands up the REPL's and the explorer's sessions against the WASI preopens. Returns false if the
/// compiler fails to come up (a missing or unreadable standard library). Idempotent.
export fn replInit() bool {
    result_len = 0;
    if (session != null) return true;

    var writer = std.Io.Writer.fixed(&result_buffer);
    defer result_len = writer.end;
    const repl_session = Session.init(gpa, zig_lib, cache_dir, session_dir) catch |err| {
        writer.print("the session failed to start: {t}\n", .{err}) catch {};
        return false;
    };
    explorer = Session.init(gpa, zig_lib, cache_dir, explorer_dir) catch |err| {
        writer.print("the explorer's session failed to start: {t}\n", .{err}) catch {};
        repl_session.deinit();
        return false;
    };
    line_input.setup(gpa);
    session = repl_session;
    return true;
}

/// The first `len` input bytes, trimmed, or null when they are blank or longer than the input
/// buffer; an over-long input is reported to `writer`.
fn inputTrimmed(len: usize, writer: *std.Io.Writer) ?[]const u8 {
    if (len > input_bytes_max) {
        InputShape.writeInputTooLong(writer, len) catch {};
        return null;
    }

    const input = std.mem.trim(u8, input_buffer[0..len], " \t\r\n");
    if (input.len == 0) return null;
    return input;
}

/// Evaluates the first `len` input bytes in the REPL's session, leaving what the line printed and
/// its rendered value (or the analysis error) in the result buffer. A declaration renders nothing;
/// a line starting with `:` runs a command (see `drivers_wasm.commands`).
export fn replEvalLine(len: usize) void {
    result_len = 0;
    const active = session orelse return;

    var writer = std.Io.Writer.fixed(&result_buffer);
    defer result_len = writer.end;
    const input = inputTrimmed(len, &writer) orelse return;

    if (input[0] == ':') {
        Commands.dispatch(active, input[1..], &writer) catch |err| reportStop(&writer, err);
        return;
    }

    const zcu = active.zcu();
    const result = repl.eval.report(active, input, &writer) catch |err| switch (err) {
        // ? The reason is in the result buffer.
        error.AnalysisFailed => return,
        else => return reportStop(&writer, err),
    };
    const value = result orelse return;
    repl.render.Value.render(value, zcu, &writer) catch |err| return reportStop(&writer, err);
    writer.writeByte('\n') catch |err| reportStop(&writer, err);
}

/// Ends a result an error stopped. A full result buffer ends with `Session.truncated_marker` in
/// place of its last bytes; any other error is named.
fn reportStop(writer: *std.Io.Writer, err: anyerror) void {
    if (err != error.WriteFailed) {
        if (writer.print("internal error: {t}\n", .{err})) return else |_| {}
    }
    const marker = Session.truncated_marker;
    writer.end = writer.buffer.len - marker.len;
    writer.writeAll(marker) catch unreachable;
}

/// Evaluates the first `len` input bytes in the explorer's session, leaving `=> value   type: T`
/// (or the analysis error) in the result buffer. The session is reset first, so the snippet sees
/// only its own declarations and the REPL's session is untouched.
export fn replPreview(len: usize) void {
    result_len = 0;
    var active = explorer orelse return;

    var writer = std.Io.Writer.fixed(&result_buffer);
    defer result_len = writer.end;
    const input = inputTrimmed(len, &writer) orelse return;

    assert(explorer_previews <= explorer_previews_max);
    if (explorer_previews == explorer_previews_max) {
        active.deinit();
        explorer = null;
        explorer_previews = 0;
        active = Session.init(gpa, zig_lib, cache_dir, explorer_dir) catch |err| {
            writer.print("the explorer failed to restart: {t}\n", .{err}) catch {};
            return;
        };
        explorer = active;
    }
    explorer_previews += 1;

    active.reset() catch |err| return reportStop(&writer, err);
    const result = repl.eval.report(active, input, &writer) catch |err| switch (err) {
        // ? The reason is in the result buffer.
        error.AnalysisFailed => return,
        else => return reportStop(&writer, err),
    };
    const value = result orelse return;
    const zcu = active.zcu();
    writer.writeAll("=> ") catch |err| return reportStop(&writer, err);
    repl.render.Value.render(value, zcu, &writer) catch |err| return reportStop(&writer, err);
    const type_text = "   type: {f}\n";
    writer.print(type_text, .{value.typeOf(zcu).fmt(zcu)}) catch |err| reportStop(&writer, err);
}

/// Outlines the first `len` input bytes as `{ source, ast, zir }` JSON in the result buffer. The
/// explorer parses and lowers the snippet standalone; a fresh arena per call bounds its scratch.
export fn replOutline(len: usize) void {
    result_len = 0;

    var writer = std.Io.Writer.fixed(&result_buffer);
    defer result_len = writer.end;
    if (len > input_bytes_max) {
        repl.explore.emitEmpty(&writer, "input too long") catch {};
        return;
    }
    const input = std.mem.trim(u8, input_buffer[0..len], " \t\r\n");
    if (input.len == 0) {
        repl.explore.emitEmpty(&writer, null) catch {};
        return;
    }

    var arena: std.heap.ArenaAllocator = .init(gpa);
    defer arena.deinit();
    repl.explore.writeJson(arena.allocator(), input, &writer) catch |err| {
        writer.end = 0;
        repl.explore.emitEmpty(&writer, @errorName(err)) catch {};
    };
}

/// Feeds the first `len` input bytes, xterm key sequences, to the shared line editor. Read
/// `replInputBuffer*`/`replInputCursor` afterward to render, and `replInputTakeSubmitted` for a
/// completed line to evaluate. Returns false when the editor fails, with the error in the result
/// buffer.
export fn replInputFeed(len: usize) bool {
    assert(session != null);
    assert(len <= input_bytes_max);
    result_len = 0;
    line_input.feed(input_buffer[0..len]) catch |err| {
        var writer = std.Io.Writer.fixed(&result_buffer);
        defer result_len = writer.end;
        reportStop(&writer, err);
        return false;
    };
    return true;
}

export fn replInputBufferPtr() [*]const u8 {
    return line_input.buffer().ptr;
}

export fn replInputBufferLen() usize {
    return line_input.buffer().len;
}

export fn replInputCursor() usize {
    return line_input.cursor();
}

/// The length of the oldest submitted line not yet taken (Enter was pressed), or -1 if none; its
/// bytes are at `replInputSubmittedPtr` until the next take.
export fn replInputTakeSubmitted() isize {
    if (line_input.takeSubmitted()) |line| return @intCast(line.len);
    return -1;
}

export fn replInputSubmittedPtr() [*]const u8 {
    return line_input.taken.?.ptr;
}

/// Writes the registered themes as JSON into the result buffer, so a graphical frontend paints its
/// surfaces and prompt from the same registry the tty draws from.
export fn replThemes() void {
    result_len = 0;
    var writer = std.Io.Writer.fixed(&result_buffer);
    defer result_len = writer.end;

    // ? Project away the prompt text and its SGR bytes; std.json renders the rest.
    const Entry = struct {
        name: []const u8,
        accent: Theme.Rgb,
        palette: Theme.Palette,
    };
    var entries: [Theme.registered.len]Entry = undefined;
    for (Theme.registered, &entries) |theme, *entry| {
        entry.* = .{
            .name = theme.name,
            .accent = theme.primary.color.rgb,
            .palette = theme.palette,
        };
    }
    // ? The registry is fixed at compile time, so its JSON fitting the buffer is a build invariant.
    std.json.Stringify.value(entries[0..], .{}, &writer) catch unreachable;
}

/// Compiles the environment's file at the path in the first `len` input bytes, relative to
/// `/cache/environment`, to a runnable wasm, and leaves the program's path in the result buffer;
/// its `@import`s resolve among the environment's files. Returns false on a compile error, leaving
/// the diagnostics in the result buffer.
export fn replCompile(len: usize) bool {
    result_len = 0;
    const active = session orelse return false;

    var writer = std.Io.Writer.fixed(&result_buffer);
    defer result_len = writer.end;
    const path = inputTrimmed(len, &writer) orelse return false;
    const deep = environmentNestsTooDeeply(active, &writer) catch |err| {
        writer.print("internal error: {t}\n", .{err}) catch {};
        return false;
    };
    if (deep) return false;

    repl.codegen.compileFile(
        gpa,
        &active.env,
        zig_lib,
        cache_dir,
        .{ .cpu_arch = .wasm32, .os_tag = .wasi },
        .Exe,
        environment_dir,
        path,
        program_name,
        &writer,
    ) catch |err| switch (err) {
        // ? The compiler's diagnostics are in the result buffer.
        error.CompileFailed => return false,
        else => {
            reportStop(&writer, err);
            return false;
        },
    };
    writer.writeAll(zig_lib ++ "/" ++ program_name) catch unreachable;
    return true;
}

/// Compiles the input for x86_64 as the explorer's outline lays it out (see
/// `repl.explore.prepare`), so its ZIR has the outline's indices, and writes each function's AIR,
/// MIR and assembly to the result buffer as JSON with spans in the input (see `repl.lowering`). A
/// trailing expression is a function of its own, as the session runs it, and one whose result is
/// comptime-only has no code; a lone expression lowers to an empty list. Returns false on a compile
/// error, or a lowering larger than the result buffer, with the reason in the buffer.
export fn replLower(len: usize) bool {
    result_len = 0;
    const active = session orelse return false;

    var writer = std.Io.Writer.fixed(&result_buffer);
    defer result_len = writer.end;
    const input = inputTrimmed(len, &writer) orelse return false;
    const deep = InputShape.exceedsNestingDepth(gpa, input) catch |err| {
        writer.print("internal error: {t}\n", .{err}) catch {};
        return false;
    };
    if (deep) {
        writer.print("input {s}\n", .{InputShape.nesting_depth_exceeded}) catch {};
        return false;
    }
    const found = declarations(input) catch |err| {
        writer.print("internal error: {t}\n", .{err}) catch {};
        return false;
    };
    var lowering: repl.lowering.Lowering = .init(gpa);
    defer lowering.deinit();
    if (found != null) {
        var prepared = repl.explore.prepare(gpa, input) catch |err| {
            writer.print("internal error: {t}\n", .{err}) catch {};
            return false;
        };
        defer prepared.deinit(gpa);
        repl.lowering.active = &lowering;
        defer repl.lowering.active = null;
        repl.codegen.compile(
            gpa,
            &active.env,
            zig_lib,
            cache_dir,
            .{ .cpu_arch = .x86_64, .os_tag = .linux },
            .Obj,
            prepared.src,
            "out.o",
            &writer,
        ) catch |err| switch (err) {
            // ? The compiler's diagnostics are in the result buffer.
            error.CompileFailed => return false,
            else => {
                reportStop(&writer, err);
                return false;
            },
        };
        lowering.translate(prepared.view());
    }

    writer.end = 0;
    lowering.writeJson(&writer) catch {
        writer.end = 0;
        const message = "the lowering is too large to show (max {d} bytes)\n";
        writer.print(message, .{result_bytes_max}) catch {};
        return false;
    };
    return true;
}

/// Whether a `.zig` file of the environment nests deeper than the compiler follows on the engine's
/// stack (see `InputShape.nesting_depth_max`); the first such file is named in `writer`.
fn environmentNestsTooDeeply(active: *Session, writer: *std.Io.Writer) !bool {
    const io = active.io;
    const cache = active.dirs.global_cache.handle;
    var environment = try cache.openDir(io, environment_dir, .{ .iterate = true });
    defer environment.close(io);
    var walker = try environment.walk(gpa);
    defer walker.deinit(io);

    while (try walker.next(io)) |entry| {
        if (entry.kind != .file or !std.mem.endsWith(u8, entry.path, ".zig")) continue;
        const source = try environment.readFileAlloc(io, entry.path, gpa, source_bytes_max);
        defer gpa.free(source);
        if (!try InputShape.exceedsNestingDepth(gpa, source)) continue;

        try writer.print("{s} {s}\n", .{ entry.path, InputShape.nesting_depth_exceeded });
        return true;
    }
    return false;
}

/// The declarations in `input`, or null when it is a lone expression.
fn declarations(input: []const u8) !?[]const u8 {
    if (try InputShape.splitTrailingExpr(gpa, input)) |split| return split.decls;
    return switch (try InputShape.shapeOf(gpa, input)) {
        .declaration => input,
        .expression => null,
    };
}
