//! Multi-line REPL editor over the `terminal/` subsystem: consumes canonical `Event`s, emits one
//! assembled input per `readLine`. Full-redraw on every state change (the whole buffer is
//! re-emitted, the cursor repositioned via CSI). `buffer` is UTF-8, and the cursor is a byte index
//! into it at the start of a codepoint, moved a codepoint at a time. Each codepoint takes the
//! columns a terminal gives it (see `codepoint_width`). A byte outside a valid UTF-8 sequence,
//! which a paste may carry, counts as a codepoint of its own, one column wide, and so does a
//! control character.

const std = @import("std");
const assert = std.debug.assert;
const Device = @import("device").Device;
const Event = @import("device").Event;
const Theme = @import("Theme.zig");
const codepoint_width = @import("codepoint_width.zig");
const ColorLevel = @import("device").Color.ColorLevel;

const LineEditor = @This();

pub const history_max_entries: u32 = 1000;

/// Every method but `readLine` writes only here.
writer: *std.Io.Writer,
gpa: std.mem.Allocator,
/// The longest input the editor takes, which is what its consumer accepts as a line.
input_bytes_max: u32,
buffer: std.ArrayList(u8),
cursor: u32,
/// Visible rows the current draw occupies (prompt line + one per
/// embedded `\n`); the next redraw clears this far below.
lines_drawn: u32,
/// Display row the cursor sat at after the previous draw (0 = top
/// row). The next redraw moves up by exactly this to reach row 0;
/// `lines_drawn - 1` would overshoot when the cursor wasn't on the
/// bottom row, wiping prompt + history above the input area.
cursor_row_drawn: u32,
/// Ring of previously-submitted inputs, oldest-first; entries are gpa-owned.
history: std.ArrayList([]u8),
/// 0 = newest entry; null = not in recall mode (editing live draft).
history_offset: ?u32,
/// Snapshot of `buffer` before entering history mode, so down-past-newest
/// can restore the in-progress edit.
draft: std.ArrayList(u8),

pub fn init(gpa: std.mem.Allocator, writer: *std.Io.Writer, input_bytes_max: u32) LineEditor {
    assert(@intFromPtr(writer) != 0);
    assert(input_bytes_max > 0);
    return .{
        .writer = writer,
        .gpa = gpa,
        .input_bytes_max = input_bytes_max,
        .buffer = .empty,
        .cursor = 0,
        .lines_drawn = 0,
        .cursor_row_drawn = 0,
        .history = .empty,
        .history_offset = null,
        .draft = .empty,
    };
}

/// `readLine` calls this then redraws; the wasm frontend calls it after a submit.
pub fn beginLine(editor: *LineEditor) void {
    editor.buffer.clearRetainingCapacity();
    editor.cursor = 0;
    editor.lines_drawn = 0;
    editor.cursor_row_drawn = 0;
    editor.history_offset = null;
    editor.draft.clearRetainingCapacity();
}

pub fn deinit(editor: *LineEditor) void {
    for (editor.history.items) |entry| editor.gpa.free(entry);
    editor.history.deinit(editor.gpa);
    editor.draft.deinit(editor.gpa);
    editor.buffer.deinit(editor.gpa);
    editor.* = undefined;
}

/// Null on EOF (Ctrl+D on empty buffer, or the terminal closing). The returned slice points into
/// the editor's buffer and the next `readLine` overwrites it.
pub fn readLine(editor: *LineEditor, device: *Device, theme: *const Theme) !?[]const u8 {
    assert(@intFromPtr(editor) != 0);
    assert(@intFromPtr(device) != 0);
    const level = device.color_level;

    editor.beginLine();
    try editor.redraw(theme, level);

    while (true) {
        const maybe_event = try device.readEvent();
        const event = maybe_event orelse return null;
        const outcome = try editor.applyEvent(event);
        switch (outcome) {
            .continue_reading => try editor.redraw(theme, level),
            .submit => {
                try editor.moveCursorBelowInput();
                try editor.pushHistory(editor.buffer.items);
                return editor.buffer.items;
            },
            .eof_empty => {
                try editor.moveCursorBelowInput();
                return null;
            },
        }
    }
}

/// Moves onto a fresh row below the last input row, so the caller's output doesn't overwrite
/// the input rows the final redraw left the cursor among.
fn moveCursorBelowInput(editor: *LineEditor) !void {
    assert(editor.lines_drawn >= 1);
    assert(editor.cursor_row_drawn < editor.lines_drawn);
    const rows_below = editor.lines_drawn - editor.cursor_row_drawn;
    if (rows_below > 1) {
        try editor.writer.print("\x1b[{d}B", .{rows_below - 1});
    }
    try editor.writer.writeAll("\r\n");
    try editor.writer.flush();
}

pub fn pushHistory(editor: *LineEditor, input: []const u8) !void {
    const trimmed = std.mem.trim(u8, input, " \t\r\n");
    if (trimmed.len == 0) return;
    if (editor.history.items.len > 0) {
        const last = editor.history.items[editor.history.items.len - 1];
        if (std.mem.eql(u8, last, trimmed)) return;
    }
    if (editor.history.items.len >= history_max_entries) {
        const oldest = editor.history.orderedRemove(0);
        editor.gpa.free(oldest);
    }
    const copy = try editor.gpa.dupe(u8, trimmed);
    errdefer editor.gpa.free(copy);
    try editor.history.append(editor.gpa, copy);
}

pub const Outcome = enum { continue_reading, submit, eof_empty };

pub fn applyEvent(editor: *LineEditor, event: Event.Event) !Outcome {
    assert(@intFromPtr(editor) != 0);
    assert(editor.cursor <= editor.buffer.items.len);
    return switch (event) {
        .key_press, .key_repeat => |k| editor.applyKey(k),
        .key_release, .focus_in, .focus_out, .resize => .continue_reading,
        .paste => |bytes| editor.applyPaste(bytes),
        .eof => .eof_empty,
    };
}

fn applyKey(editor: *LineEditor, key: Event.Key) !Outcome {
    if (key.codepoint == Event.key.enter) {
        if (key.modifiers.shift) return editor.insertCodepoint('\n');
        return .submit;
    }
    if (key.modifiers.ctrl) return editor.applyCtrl(key.codepoint);
    return switch (key.codepoint) {
        Event.key.backspace => editor.backspace(),
        Event.key.delete => editor.deleteForward(),
        Event.key.left => editor.moveLeft(),
        Event.key.right => editor.moveRight(),
        Event.key.home => editor.moveToLineStart(),
        Event.key.end => editor.moveToLineEnd(),
        Event.key.up => editor.moveUp(),
        Event.key.down => editor.moveDown(),
        Event.key.tab => editor.insertCodepoint('\t'),
        // ? The rest are characters, apart from C1 controls, surrogate halves, and the
        // Private-Use Area where functional keys live (see `Event.key`).
        0x20...0x7e,
        0xa0...0xd7ff,
        0xf900...0x10ffff,
        => editor.insertCodepoint(key.codepoint),
        else => .continue_reading,
    };
}

fn applyCtrl(editor: *LineEditor, codepoint: u21) !Outcome {
    return switch (codepoint) {
        'c' => editor.cancelInput(),
        'd' => if (editor.buffer.items.len == 0) .eof_empty else .continue_reading,
        'l' => editor.clearScreen(),
        'a' => editor.moveToLineStart(),
        'e' => editor.moveToLineEnd(),
        'k' => editor.deleteToLineEnd(),
        else => .continue_reading,
    };
}

/// Beeps and leaves the line as it is when the codepoint doesn't fit in it.
fn insertCodepoint(editor: *LineEditor, codepoint: u21) !Outcome {
    assert(editor.cursor <= editor.buffer.items.len);
    var encoded: [4]u8 = undefined;
    // ? The callers pass only codepoints UTF-8 encodes, which excludes surrogate halves and
    // values past U+10FFFF.
    const encoded_len = std.unicode.utf8Encode(codepoint, &encoded) catch unreachable;
    if (editor.buffer.items.len + encoded_len > editor.input_bytes_max) return editor.beep();
    try editor.buffer.insertSlice(editor.gpa, editor.cursor, encoded[0..encoded_len]);
    editor.cursor += encoded_len;
    assert(editor.cursor <= editor.buffer.items.len);
    return .continue_reading;
}

/// Inserts the pasted bytes at the cursor. A paste longer than the line has room for is cut at
/// the last codepoint that fits, and beeps, as typing past the limit does.
fn applyPaste(editor: *LineEditor, bytes: []const u8) !Outcome {
    assert(editor.cursor <= editor.buffer.items.len);
    assert(editor.buffer.items.len <= editor.input_bytes_max);
    assert(bytes.len < std.math.maxInt(u32));
    const room = editor.input_bytes_max - @as(u32, @intCast(editor.buffer.items.len));

    var fitting: u32 = 0;
    while (fitting < bytes.len) {
        const end = codepointEnd(bytes, fitting);
        if (end > room) break;
        fitting = end;
    }
    try editor.buffer.insertSlice(editor.gpa, editor.cursor, bytes[0..fitting]);
    editor.cursor += fitting;
    assert(editor.buffer.items.len <= editor.input_bytes_max);

    if (fitting < bytes.len) return editor.beep();
    return .continue_reading;
}

fn backspace(editor: *LineEditor) !Outcome {
    assert(editor.cursor <= editor.buffer.items.len);
    if (editor.cursor == 0) return editor.beep();
    const start = codepointStart(editor.buffer.items, editor.cursor);
    editor.buffer.replaceRangeAssumeCapacity(start, editor.cursor - start, &.{});
    editor.cursor = start;
    assert(editor.cursor <= editor.buffer.items.len);
    return .continue_reading;
}

fn deleteForward(editor: *LineEditor) !Outcome {
    assert(editor.cursor <= editor.buffer.items.len);
    if (editor.cursor >= editor.buffer.items.len) return editor.beep();
    const end = codepointEnd(editor.buffer.items, editor.cursor);
    editor.buffer.replaceRangeAssumeCapacity(editor.cursor, end - editor.cursor, &.{});
    assert(editor.cursor <= editor.buffer.items.len);
    return .continue_reading;
}

fn deleteToLineEnd(editor: *LineEditor) !Outcome {
    const removed = editor.lineEnd(editor.cursor) - editor.cursor;
    if (removed == 0) return editor.beep();
    editor.buffer.replaceRangeAssumeCapacity(editor.cursor, removed, &.{});
    return .continue_reading;
}

fn moveLeft(editor: *LineEditor) !Outcome {
    if (editor.cursor > 0) editor.cursor = codepointStart(editor.buffer.items, editor.cursor);
    return .continue_reading;
}

fn moveRight(editor: *LineEditor) !Outcome {
    if (editor.cursor < editor.buffer.items.len) {
        editor.cursor = codepointEnd(editor.buffer.items, editor.cursor);
    }
    return .continue_reading;
}

fn moveToLineStart(editor: *LineEditor) !Outcome {
    editor.cursor = editor.lineStart(editor.cursor);
    return .continue_reading;
}

fn moveToLineEnd(editor: *LineEditor) !Outcome {
    editor.cursor = editor.lineEnd(editor.cursor);
    return .continue_reading;
}

fn moveUp(editor: *LineEditor) !Outcome {
    if (editor.history_offset != null) return editor.recallOlder();
    if (!editor.onFirstBufferRow()) return editor.moveUpWithinBuffer();
    return editor.recallOlder();
}

fn moveDown(editor: *LineEditor) !Outcome {
    if (editor.history_offset != null) return editor.recallNewer();
    if (!editor.onLastBufferRow()) return editor.moveDownWithinBuffer();
    return .continue_reading;
}

fn onFirstBufferRow(editor: *LineEditor) bool {
    return editor.lineStart(editor.cursor) == 0;
}

fn onLastBufferRow(editor: *LineEditor) bool {
    return editor.lineEnd(editor.cursor) == editor.buffer.items.len;
}

/// Moves to the row above, at the same column or the row's end when it is shorter.
fn moveUpWithinBuffer(editor: *LineEditor) !Outcome {
    const col = editor.currentColumn();
    const start = editor.lineStart(editor.cursor);
    if (start == 0) return editor.beep();
    const above_end = start - 1;
    editor.cursor = editor.columnPosition(editor.lineStart(above_end), col);
    return .continue_reading;
}

/// Moves to the row below, at the same column or the row's end when it is shorter.
fn moveDownWithinBuffer(editor: *LineEditor) !Outcome {
    const col = editor.currentColumn();
    const end = editor.lineEnd(editor.cursor);
    if (end == editor.buffer.items.len) return editor.beep();
    const below_start = end + 1;
    editor.cursor = editor.columnPosition(below_start, col);
    return .continue_reading;
}

fn recallOlder(editor: *LineEditor) !Outcome {
    if (editor.history.items.len == 0) return editor.beep();
    const next_offset: u32 = if (editor.history_offset) |o|
        @min(o + 1, @as(u32, @intCast(editor.history.items.len - 1)))
    else
        0;
    if (editor.history_offset == null) try editor.saveDraft();
    if (editor.history_offset != null and next_offset == editor.history_offset.?) {
        return editor.beep();
    }
    editor.history_offset = next_offset;
    try editor.replaceWithHistory(next_offset);
    return .continue_reading;
}

fn recallNewer(editor: *LineEditor) !Outcome {
    const offset = editor.history_offset orelse return editor.beep();
    if (offset == 0) {
        editor.history_offset = null;
        try editor.restoreDraft();
        return .continue_reading;
    }
    const new_offset = offset - 1;
    editor.history_offset = new_offset;
    try editor.replaceWithHistory(new_offset);
    return .continue_reading;
}

fn saveDraft(editor: *LineEditor) !void {
    editor.draft.clearRetainingCapacity();
    try editor.draft.appendSlice(editor.gpa, editor.buffer.items);
}

fn restoreDraft(editor: *LineEditor) !void {
    editor.buffer.clearRetainingCapacity();
    try editor.buffer.appendSlice(editor.gpa, editor.draft.items);
    editor.cursor = @intCast(editor.buffer.items.len);
}

fn replaceWithHistory(editor: *LineEditor, offset: u32) !void {
    assert(editor.history.items.len > 0);
    assert(offset < editor.history.items.len);
    const idx = editor.history.items.len - 1 - offset;
    const entry = editor.history.items[idx];
    editor.buffer.clearRetainingCapacity();
    try editor.buffer.appendSlice(editor.gpa, entry);
    editor.cursor = @intCast(editor.buffer.items.len);
    assert(editor.cursor == editor.buffer.items.len);
}

/// The columns between the start of the cursor's row and the cursor.
fn currentColumn(editor: *LineEditor) u32 {
    const items = editor.buffer.items;
    var position = editor.lineStart(editor.cursor);
    var column: u32 = 0;
    while (position < editor.cursor) {
        const end = codepointEnd(items, position);
        column += codepointColumns(items[position..end]);
        position = end;
    }
    return column;
}

/// Where column `column` of the row starting at byte `row_start` is: the first codepoint that
/// starts at or past it, or the row's end when the row is narrower.
fn columnPosition(editor: *const LineEditor, row_start: u32, column: u32) u32 {
    const items = editor.buffer.items;
    const row_end = editor.lineEnd(row_start);
    var position = row_start;
    var walked: u32 = 0;
    while (walked < column and position < row_end) {
        const end = codepointEnd(items, position);
        walked += codepointColumns(items[position..end]);
        position = end;
    }
    assert(position <= row_end);
    return position;
}

/// The columns the codepoint `sequence` encodes takes (see `codepoint_width.codepointWidth`): one
/// for a byte outside a valid UTF-8 sequence and for a codepoint that doesn't have a width.
fn codepointColumns(sequence: []const u8) u32 {
    assert(sequence.len > 0);
    const codepoint = std.unicode.utf8Decode(sequence) catch return 1;
    return codepoint_width.codepointWidth(codepoint) orelse 1;
}

/// Where the codepoint starting at byte `position` of `bytes` ends: past its UTF-8 sequence, or
/// past the one byte when a valid sequence doesn't start there.
fn codepointEnd(bytes: []const u8, position: u32) u32 {
    assert(position < bytes.len);
    const sequence_len = std.unicode.utf8ByteSequenceLength(bytes[position]) catch
        return position + 1;
    if (bytes.len - position < sequence_len) return position + 1;
    if (!std.unicode.utf8ValidateSlice(bytes[position..][0..sequence_len])) return position + 1;
    return position + sequence_len;
}

/// Where the codepoint ending at byte `position` of `bytes` starts, as `codepointEnd` divides
/// the bytes.
fn codepointStart(bytes: []const u8, position: u32) u32 {
    assert(position > 0);
    assert(position <= bytes.len);
    var start = position - 1;
    // ? A UTF-8 sequence is its first byte and up to three continuation bytes.
    while (start > 0 and position - start < 4 and bytes[start] & 0b1100_0000 == 0b1000_0000) {
        start -= 1;
    }
    if (codepointEnd(bytes, start) == position) return start;
    return position - 1;
}

/// Where the row containing byte `position` starts: just past the newline before it, or 0.
fn lineStart(editor: *const LineEditor, position: u32) u32 {
    const before = editor.buffer.items[0..position];
    const newline = std.mem.findScalarLast(u8, before, '\n') orelse return 0;
    return @intCast(newline + 1);
}

/// Where the row containing byte `position` ends: at the newline after it, or the buffer's end.
fn lineEnd(editor: *const LineEditor, position: u32) u32 {
    const items = editor.buffer.items;
    return @intCast(std.mem.findScalarPos(u8, items, position, '\n') orelse items.len);
}

fn cancelInput(editor: *LineEditor) !Outcome {
    try editor.writer.writeAll("^C\r\n");
    try editor.writer.flush();
    editor.beginLine();
    return .continue_reading;
}

fn clearScreen(editor: *LineEditor) !Outcome {
    // ? Reset the tracking fields so the next redraw doesn't move up
    // through a row that isn't there anymore.
    try editor.writer.writeAll("\x1b[2J\x1b[H");
    editor.lines_drawn = 0;
    editor.cursor_row_drawn = 0;
    return .continue_reading;
}

fn beep(editor: *LineEditor) !Outcome {
    try editor.writer.writeAll("\x07");
    try editor.writer.flush();
    return .continue_reading;
}

fn redraw(editor: *LineEditor, theme: *const Theme, level: ColorLevel) !void {
    assert(@intFromPtr(editor) != 0);
    assert(editor.cursor <= editor.buffer.items.len);
    assert(editor.lines_drawn == 0 or editor.cursor_row_drawn < editor.lines_drawn);
    const writer = editor.writer;

    if (editor.cursor_row_drawn > 0) {
        try writer.print("\x1b[{d}A", .{editor.cursor_row_drawn});
    }
    try writer.writeAll("\r\x1b[J");

    try theme.primary.write(writer, level);

    var col: u32 = @intCast(theme.primary.width());
    var row: u32 = 0;
    var cursor_col: u32 = col;
    var cursor_row: u32 = 0;
    var seen_cursor = editor.cursor == 0;

    const items = editor.buffer.items;
    var position: u32 = 0;
    while (position < items.len) {
        if (!seen_cursor and position >= editor.cursor) {
            cursor_col = col;
            cursor_row = row;
            seen_cursor = true;
        }
        const end = codepointEnd(items, position);
        if (items[position] == '\n') {
            try writer.writeAll("\r\n");
            try theme.continuation.write(writer, level);
            row += 1;
            col = @intCast(theme.continuation.width());
        } else {
            try writer.writeAll(items[position..end]);
            col += codepointColumns(items[position..end]);
        }
        position = end;
    }
    if (!seen_cursor) {
        cursor_col = col;
        cursor_row = row;
    }

    editor.lines_drawn = row + 1;
    editor.cursor_row_drawn = cursor_row;
    assert(editor.cursor_row_drawn < editor.lines_drawn);

    if (row > cursor_row) try writer.print("\x1b[{d}A", .{row - cursor_row});
    try writer.writeAll("\r");
    if (cursor_col > 0) try writer.print("\x1b[{d}C", .{cursor_col});

    try writer.flush();
}

const testing = std.testing;

/// Room for every input the editor's tests type.
pub const test_input_bytes_max: u32 = 4096;

fn keyPress(cp: u21) Event.Event {
    return .{ .key_press = .{ .codepoint = cp } };
}

fn shiftPress(cp: u21) Event.Event {
    return .{ .key_press = .{ .codepoint = cp, .modifiers = .{ .shift = true } } };
}

fn ctrlPress(cp: u21) Event.Event {
    return .{ .key_press = .{ .codepoint = cp, .modifiers = .{ .ctrl = true } } };
}

fn typeBytes(ed: *LineEditor, bytes: []const u8) !void {
    for (bytes) |b| _ = try ed.applyEvent(keyPress(b));
}

test "currentColumn: single-line buffer reports cursor offset" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    try typeBytes(&ed, "hello");
    ed.cursor = 3;
    try testing.expectEqual(@as(u32, 3), ed.currentColumn());
}

test "currentColumn: multi-line buffer reports column within current line" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    try ed.buffer.appendSlice(ed.gpa, "abc\ndefgh");
    ed.cursor = 6; // 'f' (offset 2 from line-start at 4)
    try testing.expectEqual(@as(u32, 2), ed.currentColumn());
}

test "mid-line insert preserves bytes after cursor" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    try typeBytes(&ed, "abc");
    _ = try ed.applyEvent(keyPress(Event.key.left));
    _ = try ed.applyEvent(keyPress('X'));
    try testing.expectEqualStrings("abXc", ed.buffer.items);
    try testing.expectEqual(@as(u32, 3), ed.cursor);
}

test "shift+enter inserts a newline at cursor" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    try typeBytes(&ed, "a");
    _ = try ed.applyEvent(shiftPress(Event.key.enter));
    try typeBytes(&ed, "b");
    try testing.expectEqualStrings("a\nb", ed.buffer.items);
    try testing.expectEqual(@as(u32, 3), ed.cursor);
}

test "backspace at start of continuation joins lines" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    try typeBytes(&ed, "a");
    _ = try ed.applyEvent(shiftPress(Event.key.enter));
    try typeBytes(&ed, "b");
    _ = try ed.applyEvent(keyPress(Event.key.home));
    _ = try ed.applyEvent(keyPress(Event.key.backspace));
    try testing.expectEqualStrings("ab", ed.buffer.items);
    try testing.expectEqual(@as(u32, 1), ed.cursor);
}

test "arrow up + edit leaves the cursor bookkeeping inside the drawn area" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    try typeBytes(&ed, "abc");
    _ = try ed.applyEvent(shiftPress(Event.key.enter));
    try typeBytes(&ed, "def");
    try ed.redraw(Theme.default, .none);
    _ = try ed.applyEvent(keyPress(Event.key.up));
    try ed.redraw(Theme.default, .none);
    _ = try ed.applyEvent(keyPress('X'));
    try ed.redraw(Theme.default, .none);
    try testing.expectEqualStrings("abcX\ndef", ed.buffer.items);
    // ! Guard: cursor_row_drawn set above lines_drawn made the next
    // redraw's CSI A overshoot into already-rendered terminal lines.
    try testing.expect(ed.cursor_row_drawn < ed.lines_drawn);
}

test "moveCursorBelowInput descends past last input row before newline" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    try typeBytes(&ed, "a");
    _ = try ed.applyEvent(shiftPress(Event.key.enter));
    try typeBytes(&ed, "b");
    try ed.redraw(Theme.default, .none);
    _ = try ed.applyEvent(keyPress(Event.key.up));
    try ed.redraw(Theme.default, .none);
    aw.clearRetainingCapacity();
    try ed.moveCursorBelowInput();
    const out = aw.writer.buffered();
    // ! Guard: the trailing `\r\n` needs a cursor-down before it, or it lands inside the input
    // area and the caller's output overwrites the last input row.
    try testing.expect(std.mem.indexOf(u8, out, "\x1b[1B") != null);
    try testing.expect(std.mem.endsWith(u8, out, "\r\n"));
}

test "history recall replaces buffer with prior entry" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    try ed.pushHistory("foo");
    try ed.pushHistory("bar");
    _ = try ed.applyEvent(keyPress(Event.key.up));
    try testing.expectEqualStrings("bar", ed.buffer.items);
    _ = try ed.applyEvent(keyPress(Event.key.up));
    try testing.expectEqualStrings("foo", ed.buffer.items);
    _ = try ed.applyEvent(keyPress(Event.key.down));
    try testing.expectEqualStrings("bar", ed.buffer.items);
    _ = try ed.applyEvent(keyPress(Event.key.down));
    try testing.expectEqualStrings("", ed.buffer.items);
}

test "history dedups consecutive identical entries" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    try ed.pushHistory("foo");
    try ed.pushHistory("foo");
    try ed.pushHistory("bar");
    try testing.expectEqual(@as(usize, 2), ed.history.items.len);
}

test "paste with embedded newline splits into multi-line buffer" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    _ = try ed.applyEvent(.{ .paste = "abc\ndef" });
    try testing.expectEqualStrings("abc\ndef", ed.buffer.items);
    try testing.expectEqual(@as(u32, 7), ed.cursor);
}

test "a paste past the limit inserts what fits and beeps" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, 4);
    defer ed.deinit();
    try typeBytes(&ed, "a");
    _ = try ed.applyEvent(.{ .paste = "bcdef" });
    try testing.expectEqualStrings("abcd", ed.buffer.items);
    try testing.expectEqual(@as(u32, 4), ed.cursor);
    try testing.expect(std.mem.findScalar(u8, aw.writer.buffered(), 0x07) != null);
}

test "a paste cut by the limit ends on a codepoint boundary" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, 4);
    defer ed.deinit();
    _ = try ed.applyEvent(.{ .paste = "a\u{e9}\u{e9}" });
    try testing.expectEqualStrings("a\u{e9}", ed.buffer.items);
    try testing.expect(std.mem.findScalar(u8, aw.writer.buffered(), 0x07) != null);
}

test "a paste that fits doesn't beep" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, 4);
    defer ed.deinit();
    _ = try ed.applyEvent(.{ .paste = "abcd" });
    try testing.expectEqualStrings("abcd", ed.buffer.items);
    try testing.expect(std.mem.findScalar(u8, aw.writer.buffered(), 0x07) == null);
}

test "a character too long for the room left beeps and leaves the line" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, 2);
    defer ed.deinit();
    try typeBytes(&ed, "a");
    _ = try ed.applyEvent(keyPress(0xe9));
    try testing.expectEqualStrings("a", ed.buffer.items);
    try testing.expect(std.mem.findScalar(u8, aw.writer.buffered(), 0x07) != null);
}

test "a multibyte character moves and deletes as one codepoint" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    try typeBytes(&ed, "a");
    _ = try ed.applyEvent(keyPress(0xe9));
    _ = try ed.applyEvent(keyPress(0x1f600));
    try testing.expectEqualStrings("a\u{e9}\u{1f600}", ed.buffer.items);
    try testing.expectEqual(@as(u32, 7), ed.cursor);

    _ = try ed.applyEvent(keyPress(Event.key.backspace));
    try testing.expectEqualStrings("a\u{e9}", ed.buffer.items);
    try testing.expectEqual(@as(u32, 3), ed.cursor);

    _ = try ed.applyEvent(keyPress(Event.key.left));
    try testing.expectEqual(@as(u32, 1), ed.cursor);
    _ = try ed.applyEvent(keyPress(Event.key.right));
    try testing.expectEqual(@as(u32, 3), ed.cursor);
    _ = try ed.applyEvent(keyPress(Event.key.left));
    _ = try ed.applyEvent(keyPress(Event.key.delete));
    try testing.expectEqualStrings("a", ed.buffer.items);
}

test "a functional key in the Private-Use Area isn't inserted" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    _ = try ed.applyEvent(keyPress(Event.key.f5));
    _ = try ed.applyEvent(keyPress(Event.key.page_up));
    try testing.expectEqualStrings("", ed.buffer.items);
}

test "up and down move to the same column, counted in terminal columns" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    try ed.buffer.appendSlice(ed.gpa, "abcd\n\u{e9}\u{e9}x");
    ed.cursor = 9; // past the second U+00E9, column 2
    _ = try ed.applyEvent(keyPress(Event.key.up));
    try testing.expectEqual(@as(u32, 2), ed.cursor);
    _ = try ed.applyEvent(keyPress(Event.key.down));
    try testing.expectEqual(@as(u32, 9), ed.cursor);
}

test "redraw draws a multibyte character one column wide" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    _ = try ed.applyEvent(keyPress(0xe9));
    try ed.redraw(Theme.default, .none);
    var expected_buffer: [16]u8 = undefined;
    const column = Theme.default.primary.width() + 1;
    const expected = try std.fmt.bufPrint(&expected_buffer, "\r\x1b[{d}C", .{column});
    try testing.expect(std.mem.endsWith(u8, aw.writer.buffered(), expected));
}

test "redraw places the cursor past a wide character's two columns and a combining mark's none" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    _ = try ed.applyEvent(keyPress(0x4e2d)); // a CJK ideograph, two columns
    _ = try ed.applyEvent(keyPress('e'));
    _ = try ed.applyEvent(keyPress(0x0301)); // a combining acute accent, no column
    try ed.redraw(Theme.default, .none);
    var expected_buffer: [16]u8 = undefined;
    const column = Theme.default.primary.width() + 3;
    const expected = try std.fmt.bufPrint(&expected_buffer, "\r\x1b[{d}C", .{column});
    try testing.expect(std.mem.endsWith(u8, aw.writer.buffered(), expected));
}

test "up and down land on the codepoint at the column, past a wide character" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    try ed.buffer.appendSlice(ed.gpa, "abcd\n\u{4e2d}x");
    ed.cursor = 8; // past the ideograph, column 2
    _ = try ed.applyEvent(keyPress(Event.key.up));
    try testing.expectEqual(@as(u32, 2), ed.cursor);
    _ = try ed.applyEvent(keyPress(Event.key.down));
    try testing.expectEqual(@as(u32, 8), ed.cursor);
}

test "ctrl+a then ctrl+e bookend cursor across line" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    try typeBytes(&ed, "hello world");
    _ = try ed.applyEvent(ctrlPress('a'));
    try testing.expectEqual(@as(u32, 0), ed.cursor);
    _ = try ed.applyEvent(ctrlPress('e'));
    try testing.expectEqual(@as(u32, 11), ed.cursor);
}

test "ctrl+k kills from cursor to end of line" {
    var aw: std.Io.Writer.Allocating = .init(testing.allocator);
    defer aw.deinit();
    var ed = LineEditor.init(testing.allocator, &aw.writer, test_input_bytes_max);
    defer ed.deinit();
    try typeBytes(&ed, "abcdef");
    ed.cursor = 3;
    _ = try ed.applyEvent(ctrlPress('k'));
    try testing.expectEqualStrings("abc", ed.buffer.items);
    try testing.expectEqual(@as(u32, 3), ed.cursor);
}
