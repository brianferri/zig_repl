//! The browser REPL's wasm entry: an export-driven module over the real compiler.
//!
//! The browser keeps its sessions alive across inputs, so the module exports functions the host
//! calls per line; a `_start` loop would exit and free them after one line. The compiler's
//! filesystem is WASI: the host supplies `/lib/std` and `/cache` as preopens through a
//! `wasi_snapshot_preview1` shim, and the environment's files live in `/cache/project`.
//!
//! The ABI is line-in / text-out through fixed buffers: the host writes an input of up to
//! `replInputBytesMax` bytes into the input buffer, calls an export with its length, then reads the
//! result out of the result buffer. Views into linear memory must be taken after each call, since
//! allocation can grow (and move) memory.
//!
//! Two sessions run side by side: the REPL's, which keeps every line, and the explorer's, which
//! previews one snippet at a time and is reset before each, so exploring leaves the REPL unchanged.

const std = @import("std");
const repl = @import("repl");
const drivers_wasm = @import("drivers").wasm;

const Session = repl.Session;
const Commands = drivers_wasm.commands;
const assert = std.debug.assert;
const LineInput = drivers_wasm.LineInput;
const themes = drivers_wasm.themes;

const gpa = std.heap.wasm_allocator;

const zig_lib = "/lib";
const cache_dir = "/cache";
/// Where the REPL's and the explorer's sessions grow their source files, in the cache directory.
const session_dir = "repl_session";
const explorer_dir = "explorer_session";
/// Where the environment's files live, in the cache directory; the host writes them there.
const project_dir = "project";

const input_bytes_max = 16 * 1024;
const result_bytes_max = 256 * 1024;
/// The largest environment file read whole, to check its nesting before a run.
const source_bytes_max: std.Io.Limit = .limited(16 * 1024 * 1024);
const nesting_depth_max = repl.InputShape.max_nesting_depth;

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

/// The most bytes the input buffer holds.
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
    if (session != null) return true;

    const repl_session = Session.init(gpa, zig_lib, cache_dir, session_dir) catch return false;
    explorer = Session.init(gpa, zig_lib, cache_dir, explorer_dir) catch {
        repl_session.deinit();
        return false;
    };
    line_input.setup(gpa);
    session = repl_session;
    return true;
}

/// The first `len` input bytes, trimmed, or null when they are blank or longer than the input
/// buffer holds; an over-long input is reported to `writer`.
fn inputTrimmed(len: usize, writer: *std.Io.Writer) ?[]const u8 {
    if (len > input_bytes_max) {
        writer.print("input too long: {d} bytes (max {d})\n", .{ len, input_bytes_max }) catch {};
        return null;
    }

    const input = std.mem.trim(u8, input_buffer[0..len], " \t\r\n");
    if (input.len == 0) return null;
    return input;
}

/// Evaluates the first `len` input bytes in the REPL's session, leaving what the line printed and
/// its rendered value (or the analysis error) in the result buffer. A declaration renders nothing;
/// a line starting with `:` runs a command (see `drivers_wasm.commands`).
export fn replEval(len: usize) void {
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
    const result = repl.eval.report(active, input, &writer) catch |err| {
        return reportStop(&writer, err);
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
    const result = repl.eval.report(active, input, &writer) catch |err| {
        return reportStop(&writer, err);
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
export fn replExplore(len: usize) void {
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
/// completed line to evaluate.
export fn replInputFeed(len: usize) void {
    if (session == null) return;
    if (len > input_bytes_max) return;
    line_input.feed(input_buffer[0..len]) catch {};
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

/// The length of a line submitted since the last call (Enter was pressed), or -1 if none; read the
/// bytes at `replInputSubmittedPtr`. Consumed once.
export fn replInputTakeSubmitted() isize {
    if (line_input.takeSubmitted()) |line| return @intCast(line.len);
    return -1;
}

export fn replInputSubmittedPtr() [*]const u8 {
    return line_input.submitted.items.ptr;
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
        accent: themes.Theme.Rgb,
        palette: themes.Theme.Palette,
    };
    var entries: [themes.themes.len]Entry = undefined;
    for (themes.themes, &entries) |theme, *entry| {
        entry.* = .{
            .name = theme.name,
            .accent = theme.primary.color.rgb,
            .palette = theme.palette,
        };
    }
    std.json.Stringify.value(entries[0..], .{}, &writer) catch {};
}

/// Compiles the environment's file at the path in the first `len` input bytes, relative to
/// `/cache/project`, to a runnable wasm at `/lib/out.wasm`; its `@import`s resolve among the
/// environment's files. Returns false on a compile error, leaving the diagnostics in the result
/// buffer.
export fn replRun(len: usize) bool {
    result_len = 0;
    const active = session orelse return false;

    var writer = std.Io.Writer.fixed(&result_buffer);
    defer result_len = writer.end;
    const path = inputTrimmed(len, &writer) orelse return false;
    const deep = projectNestsTooDeeply(active, &writer) catch |err| {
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
        project_dir,
        path,
        // ? A WASI path is relative to a directory descriptor, and the current directory is the
        // first preopen, `/lib` (see `std.Io.Dir.cwd`). The output sits outside the cache dir,
        // beside `/lib/std`, which is all the compiler reads from `/lib`.
        "out.wasm",
        &writer,
    ) catch return false;
    return true;
}

/// Compiles the input for x86_64 as the explorer's outline lays it out (see
/// `repl.explore.prepare`), so its ZIR has the outline's indices, and writes each function's AIR,
/// MIR and assembly to the result buffer as JSON with spans in the input (see `repl.lowering`). A
/// lone expression lowers to an empty list. Returns false on a compile error, or a lowering larger
/// than the result buffer, with the reason in the buffer.
export fn replLower(len: usize) bool {
    result_len = 0;
    const active = session orelse return false;

    var writer = std.Io.Writer.fixed(&result_buffer);
    defer result_len = writer.end;
    const input = inputTrimmed(len, &writer) orelse return false;
    const deep = repl.InputShape.exceedsNestingDepth(gpa, input) catch |err| {
        writer.print("internal error: {t}\n", .{err}) catch {};
        return false;
    };
    if (deep) {
        writer.print("input nests too deeply (max depth {d})\n", .{nesting_depth_max}) catch {};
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
        ) catch return false;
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
/// stack (see `repl.InputShape.max_nesting_depth`); the first such file is named in `writer`.
fn projectNestsTooDeeply(active: *Session, writer: *std.Io.Writer) !bool {
    const io = active.io;
    const cache = active.dirs.global_cache.handle;
    var project = try cache.openDir(io, project_dir, .{ .iterate = true });
    defer project.close(io);
    var walker = try project.walk(gpa);
    defer walker.deinit(io);

    while (try walker.next(io)) |entry| {
        if (entry.kind != .file or !std.mem.endsWith(u8, entry.path, ".zig")) continue;
        const source = try project.readFileAlloc(io, entry.path, gpa, source_bytes_max);
        defer gpa.free(source);
        if (!try repl.InputShape.exceedsNestingDepth(gpa, source)) continue;

        const message = "{s} nests too deeply (max depth {d})\n";
        try writer.print(message, .{ entry.path, nesting_depth_max });
        return true;
    }
    return false;
}

/// The declarations in `input`, or null when it is a lone expression.
fn declarations(input: []const u8) !?[]const u8 {
    const InputShape = repl.InputShape;
    if (try InputShape.splitTrailingExpr(gpa, input)) |split| return split.decls;
    return switch (try InputShape.shapeOf(gpa, input)) {
        .declaration => input,
        .expression => null,
    };
}
