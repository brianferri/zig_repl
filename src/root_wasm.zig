//! The root of the browser REPL's wasm module: the functions it exports over the real compiler,
//! which the page's compiler worker instantiates and calls (see `drivers.wasm.Repl`). The module
//! doesn't have an entry point of its own.
//!
//! The browser's sessions live across inputs, so the host calls an export per line; a `_start` loop
//! would exit and free them after one line. The compiler's filesystem is WASI: the host supplies
//! `/lib/std` and `/cache` as preopens through a `wasi_snapshot_preview1` shim, and the
//! environment's files live in `/cache/environment`.
//!
//! The ABI is line-in / text-out through fixed buffers: the host writes an input of up to
//! `replInputBytesMax` bytes into the input buffer, calls an export with its length, then reads the
//! result out of the result buffer. Views into linear memory must be taken after each call, since
//! allocation can grow (and move) memory.

const Repl = @import("drivers").wasm.Repl;

var repl: Repl = .{};

/// The address the host writes an input into before calling an export with its length.
export fn replInputPtr() [*]u8 {
    return &repl.input_buffer;
}

/// The input buffer's size in bytes.
export fn replInputBytesMax() usize {
    return Repl.input_bytes_max;
}

export fn replResultPtr() [*]const u8 {
    return &repl.result_buffer;
}

export fn replResultLen() usize {
    return repl.result_len;
}

export fn replInit() bool {
    return repl.standUp();
}

export fn replEvalLine(len: usize) void {
    repl.evalLine(len);
}

export fn replPreview(len: usize) void {
    repl.preview(len);
}

export fn replOutline(len: usize) void {
    repl.outline(len);
}

/// Feeds key bytes to the line editor (see `Repl.feed`). Read `replInputBuffer*` and
/// `replInputCursor` afterward to render, and `replInputTakeSubmitted` for a completed line to
/// evaluate.
export fn replInputFeed(len: usize) bool {
    return repl.feed(len);
}

export fn replInputBufferPtr() [*]const u8 {
    return repl.line_input.buffer().ptr;
}

export fn replInputBufferLen() usize {
    return repl.line_input.buffer().len;
}

export fn replInputCursor() usize {
    return repl.line_input.cursor();
}

/// The length of the oldest submitted line not yet taken (Enter was pressed), or -1 if none; its
/// bytes are at `replInputSubmittedPtr` until the next take.
export fn replInputTakeSubmitted() isize {
    if (repl.line_input.takeSubmitted()) |line| return @intCast(line.len);
    return -1;
}

export fn replInputSubmittedPtr() [*]const u8 {
    return repl.line_input.taken.?.ptr;
}

export fn replThemes() void {
    repl.themes();
}

export fn replCompile(len: usize) bool {
    return repl.compile(len);
}

export fn replLower(len: usize) bool {
    return repl.lower(len);
}
