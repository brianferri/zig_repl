//! Drives the shared `LineEditor` from a host-fed byte stream of xterm key sequences, so the wasm
//! REPL reuses the tty's parsing, editing, and history.

const std = @import("std");
const terminal = @import("terminal");
const editor = @import("editor");
const Event = @import("device").Event;
const InputShape = @import("repl").front.InputShape;

const Parser = terminal.Parser;
const Protocol = terminal.Protocol;
const Xterm = terminal.Protocol.Xterm;
const LineEditor = editor.LineEditor;

const LineInput = @This();

const read_buffer_bytes = 512;

gpa: std.mem.Allocator,
line_editor: LineEditor,
protocols: [1]*Protocol,
discard: std.Io.Writer.Discarding,
discard_buffer: [64]u8,
read_buffer: [read_buffer_bytes]u8,
read_len: usize,
/// The lines submitted and not yet taken, oldest first.
submissions: std.ArrayList([]u8),
/// The line `takeSubmitted` returned last, freed by the next take.
taken: ?[]u8,

/// Wire the internal self-pointer -- the editor's discard sink lives inside this
/// struct -- so this runs after the value is at its final address.
pub fn setup(self: *LineInput, gpa: std.mem.Allocator) void {
    self.gpa = gpa;
    self.discard = .init(&self.discard_buffer);
    self.line_editor = LineEditor.init(gpa, &self.discard.writer, InputShape.input_bytes_max);
    self.protocols = .{Xterm.protocol()};
    self.read_len = 0;
    self.submissions = .empty;
    self.taken = null;
    self.line_editor.beginLine();
}

pub fn deinit(self: *LineInput) void {
    for (self.submissions.items) |line| self.gpa.free(line);
    self.submissions.deinit(self.gpa);
    if (self.taken) |line| self.gpa.free(line);
    self.line_editor.deinit();
}

/// Parses `bytes` a buffer at a time, so a chunk of any length reaches the editor whole, and only
/// one incomplete sequence waits for the next chunk.
pub fn feed(self: *LineInput, bytes: []const u8) !void {
    var rest = bytes;
    while (rest.len > 0) {
        // ? A sequence longer than the buffer is dropped.
        if (self.read_len == read_buffer_bytes) self.read_len = 0;
        const taken = @min(read_buffer_bytes - self.read_len, rest.len);
        @memcpy(self.read_buffer[self.read_len..][0..taken], rest[0..taken]);
        self.read_len += taken;
        rest = rest[taken..];
        try self.parsePending(rest.len > 0);
    }
}

/// Dispatches every whole sequence in the buffer. `more` says the chunk goes on past the
/// buffer, so a lone escape at its end starts a sequence, where the parser would take it for the
/// Esc key (see `Parser.parse`).
fn parsePending(self: *LineInput, more: bool) !void {
    // ? Each pass consumes >0 bytes from a finite buffer, so the loop is bounded.
    while (self.read_len > 0) {
        if (more and self.read_len == 1 and self.read_buffer[0] == 0x1b) return;
        const result = Parser.parse(self.read_buffer[0..self.read_len]);
        if (result.consumed == 0) return;
        @memmove(
            self.read_buffer[0 .. self.read_len - result.consumed],
            self.read_buffer[result.consumed..self.read_len],
        );
        self.read_len -= result.consumed;

        // ? A dropped sequence, such as a DCS reply, consumes bytes and doesn't yield a token.
        const token = result.token orelse continue;
        if (Protocol.interpret(&self.protocols, token)) |event| try self.dispatch(event);
    }
}

fn dispatch(self: *LineInput, event: Event.Event) !void {
    switch (try self.line_editor.applyEvent(event)) {
        .continue_reading => {},
        .submit => {
            const line = try self.gpa.dupe(u8, self.line_editor.buffer.items);
            errdefer self.gpa.free(line);
            try self.submissions.append(self.gpa, line);
            try self.line_editor.pushHistory(self.line_editor.buffer.items);
            self.line_editor.beginLine();
        },
        .eof_empty => {},
    }
}

pub fn buffer(self: *const LineInput) []const u8 {
    return self.line_editor.buffer.items;
}

pub fn cursor(self: *const LineInput) u32 {
    return self.line_editor.cursor;
}

/// The oldest submitted line not yet taken, or null when every one has been, so the host
/// evaluates each submission once and in order. Valid until the next take.
pub fn takeSubmitted(self: *LineInput) ?[]const u8 {
    if (self.taken) |line| self.gpa.free(line);
    self.taken = null;
    if (self.submissions.items.len == 0) return null;
    self.taken = self.submissions.orderedRemove(0);
    return self.taken;
}

test "typing, editing, submitting and recalling a line from key bytes" {
    const testing = std.testing;
    var input: LineInput = undefined;
    input.setup(testing.allocator);
    defer input.deinit();

    try input.feed("1 + 2");
    try testing.expectEqualStrings("1 + 2", input.buffer());
    try testing.expectEqual(5, input.cursor());

    try input.feed("\x7f3"); // Backspace, then 3
    try input.feed("\x1b[D\x1b[D"); // Left twice
    try testing.expectEqualStrings("1 + 3", input.buffer());
    try testing.expectEqual(3, input.cursor());

    try input.feed("\r");
    try testing.expectEqualStrings("1 + 3", input.takeSubmitted().?);
    try testing.expectEqual(null, input.takeSubmitted());

    try input.feed("\x1b[A"); // Up recalls the submitted line
    try testing.expectEqualStrings("1 + 3", input.buffer());
}

test "a chunk longer than the read buffer submits every line in it, in order" {
    const testing = std.testing;
    var input: LineInput = undefined;
    input.setup(testing.allocator);
    defer input.deinit();

    const long: [read_buffer_bytes * 2]u8 = @splat('x');
    try input.feed(&long ++ "\rsecond\r");
    try testing.expectEqualStrings(&long, input.takeSubmitted().?);
    try testing.expectEqualStrings("second", input.takeSubmitted().?);
    try testing.expectEqual(null, input.takeSubmitted());
}

test "a character sent as UTF-8 is one codepoint, also when a chunk splits it" {
    const testing = std.testing;
    var input: LineInput = undefined;
    input.setup(testing.allocator);
    defer input.deinit();

    try input.feed("\xc3\xa9");
    try testing.expectEqualStrings("\u{e9}", input.buffer());
    try testing.expectEqual(2, input.cursor());

    try input.feed("\xe2");
    try input.feed("\x82\xac");
    try testing.expectEqualStrings("\u{e9}\u{20ac}", input.buffer());

    try input.feed("\x1b[D\x7f"); // Left, then Backspace
    try testing.expectEqualStrings("\u{20ac}", input.buffer());
    try testing.expectEqual(0, input.cursor());
}

test "a sequence the parser drops doesn't stop the keys after it" {
    const testing = std.testing;
    var input: LineInput = undefined;
    input.setup(testing.allocator);
    defer input.deinit();

    try input.feed("\x1bP1$r\x1b\\ab");
    try testing.expectEqualStrings("ab", input.buffer());
}
