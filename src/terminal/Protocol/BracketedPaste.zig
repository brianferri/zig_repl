//! Bracketed-paste protocol (DECSET 2004): pasted text arrives framed as
//! `CSI 200 ~ <bytes> CSI 201 ~`, and bytes between the markers are literal even
//! when they look like escape sequences. The start marker reaches this protocol as a token and
//! opens the paste; from there to the end marker the terminal hands the raw bytes to
//! `takePasted`, so the one `Event.paste` the end marker emits carries them as received.
//!
//! Each terminal owns its instance, at a stable address (see `protocol`), and the paste storage
//! it allocates in `init`.

const std = @import("std");
const assert = std.debug.assert;
const Protocol = @import("../Protocol.zig");
const Standard = @import("../Standard.zig");

const Event = @import("device").Event;
const Csi = Standard.Csi;

const BracketedPaste = @This();

const end_marker = "\x1b[201~";

interface: Protocol = .{
    .name = "bracketedPaste",
    .query_sequence = "",
    .setup_sequence = "\x1b[?2004h",
    .teardown_sequence = "\x1b[?2004l",
    .vtable = &.{
        .tryInterpret = vtableTryInterpret,
        .detectSupport = Protocol.alwaysSupported,
    },
},
/// One byte longer than the line limit given to `init`, so a consumer that takes at most that
/// many bytes sees a longer paste arrive longer than it can take. The rest of such a paste is
/// dropped.
storage: []u8,
len: u32,
in_paste: bool,

/// `input_bytes_max` is the longest line the consumer of the paste events takes.
pub fn init(gpa: std.mem.Allocator, input_bytes_max: u32) std.mem.Allocator.Error!BracketedPaste {
    assert(input_bytes_max > 0);
    assert(input_bytes_max < std.math.maxInt(u32));
    return .{
        .storage = try gpa.alloc(u8, input_bytes_max + 1),
        .len = 0,
        .in_paste = false,
    };
}

pub fn deinit(self: *BracketedPaste, gpa: std.mem.Allocator) void {
    gpa.free(self.storage);
    self.* = undefined;
}

/// Valid only for a `BracketedPaste` at a stable address: the vtable resolves `*BracketedPaste`
/// from `&interface` via `@fieldParentPtr`.
pub fn protocol(self: *BracketedPaste) *Protocol {
    return &self.interface;
}

fn vtableTryInterpret(p: *Protocol, token: Standard.Token) Protocol.Result {
    const self: *BracketedPaste = @fieldParentPtr("interface", p);
    return self.handle(token);
}

/// Claims the start marker and opens a paste. An open paste's bytes go to `takePasted`, so every
/// token reaching here is outside a paste.
fn handle(self: *BracketedPaste, token: Standard.Token) Protocol.Result {
    assert(!self.in_paste);
    if (!isPasteStart(token)) return .not_mine;
    self.in_paste = true;
    self.len = 0;
    return .consumed;
}

fn isPasteStart(token: Standard.Token) bool {
    if (token != .csi) return false;
    const csi = token.csi;
    if (csi.final != '~') return false;
    if (csi.intermediates_count != 0) return false;
    return csi.params_count >= 1 and csi.params[0] == 200;
}

/// Takes the open paste's bytes from the front of `input`. When `input` contains the end marker,
/// `consumed` runs through it and `event` is the finished paste; otherwise every byte is taken
/// but a tail that may begin the end marker, which the next read completes.
pub fn takePasted(
    self: *BracketedPaste,
    input: []const u8,
) struct { consumed: u32, event: ?Event.Event } {
    assert(self.in_paste);
    assert(input.len > 0);
    assert(input.len < std.math.maxInt(u32));

    if (std.mem.find(u8, input, end_marker)) |end| {
        self.append(input[0..end]);
        self.in_paste = false;
        return .{
            .consumed = @intCast(end + end_marker.len),
            .event = .{ .paste = self.storage[0..self.len] },
        };
    }
    const pasted_len = input.len - endMarkerPrefixLen(input);
    self.append(input[0..pasted_len]);
    return .{ .consumed = @intCast(pasted_len), .event = null };
}

/// The length of the longest tail of `input` that is a beginning of the end marker.
fn endMarkerPrefixLen(input: []const u8) u32 {
    var prefix_len: u32 = @intCast(@min(input.len, end_marker.len - 1));
    while (prefix_len > 0) : (prefix_len -= 1) {
        if (std.mem.endsWith(u8, input, end_marker[0..prefix_len])) return prefix_len;
    }
    return 0;
}

fn append(self: *BracketedPaste, bytes: []const u8) void {
    assert(self.in_paste);
    assert(self.len <= self.storage.len);
    const fitting: u32 = @intCast(@min(bytes.len, self.storage.len - self.len));
    @memcpy(self.storage[self.len..][0..fitting], bytes[0..fitting]);
    self.len += fitting;
}

const testing = std.testing;

fn startPaste(paste: *BracketedPaste) !void {
    var start: Csi.Sequence = .{ .final = '~' };
    start.params[0] = 200;
    start.params_count = 1;
    try testing.expect(paste.handle(.{ .csi = start }) == .consumed);
}

test "bracketedPaste: start + middle + end emits one paste event" {
    var paste: BracketedPaste = try .init(testing.allocator, 64);
    defer paste.deinit(testing.allocator);
    try startPaste(&paste);

    const taken = paste.takePasted("hi" ++ end_marker ++ "x");
    try testing.expectEqual(2 + end_marker.len, taken.consumed);
    try testing.expectEqualStrings("hi", taken.event.?.paste);
    try testing.expect(!paste.in_paste);
}

test "bracketedPaste: ignored when not in a paste" {
    var paste: BracketedPaste = try .init(testing.allocator, 64);
    defer paste.deinit(testing.allocator);
    try testing.expect(paste.handle(.{ .ground = 'a' }) == .not_mine);
}

test "bracketedPaste: embedded escape sequences are delivered as received" {
    var paste: BracketedPaste = try .init(testing.allocator, 64);
    defer paste.deinit(testing.allocator);
    try startPaste(&paste);

    // ? An unterminated OSC and a CSI the parser would read with defaulted parameters.
    const pasted = "\x1b]0;title \x1b[;005A\x1bP";
    const taken = paste.takePasted(pasted ++ end_marker);
    try testing.expectEqualStrings(pasted, taken.event.?.paste);
}

test "bracketedPaste: an end marker split across reads still ends the paste" {
    var paste: BracketedPaste = try .init(testing.allocator, 64);
    defer paste.deinit(testing.allocator);
    try startPaste(&paste);

    const first = paste.takePasted("ab\x1b[20");
    try testing.expectEqual(2, first.consumed);
    try testing.expect(first.event == null);

    const last = paste.takePasted("\x1b[201~");
    try testing.expectEqualStrings("ab", last.event.?.paste);
}

test "bracketedPaste: an escape that doesn't begin the end marker is pasted" {
    var paste: BracketedPaste = try .init(testing.allocator, 64);
    defer paste.deinit(testing.allocator);
    try startPaste(&paste);

    try testing.expectEqual(4, paste.takePasted("\x1b[2x").consumed);
    try testing.expectEqualStrings("\x1b[2x", paste.takePasted(end_marker).event.?.paste);
}

test "bracketedPaste: a paste past the line limit stores one byte past it" {
    var paste: BracketedPaste = try .init(testing.allocator, 4);
    defer paste.deinit(testing.allocator);
    try startPaste(&paste);

    try testing.expect(paste.takePasted("abc").event == null);
    const taken = paste.takePasted("defgh" ++ end_marker);
    try testing.expectEqualStrings("abcde", taken.event.?.paste);
}
