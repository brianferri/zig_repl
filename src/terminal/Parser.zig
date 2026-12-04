//! Stateless ECMA-48 escape-framing classifier: dispatches the byte after ESC to a registered
//! Standard, else yields ground/bare_escape/escape_alt, with a UTF-8 sequence outside an escape
//! decoded to one ground codepoint. On incomplete input (`null` token, `consumed = 0`) the caller
//! buffers more and re-calls.

const std = @import("std");
const assert = std.debug.assert;

const Standard = @import("Standard.zig");

const Csi = Standard.Csi;
const Ss2 = Standard.Ss2;
const Ss3 = Standard.Ss3;
const Osc = Standard.Osc;
const St = Standard.St;
const StringCommand = Standard.StringCommand;

pub const Result = Standard.Result;

const standards = [_]Standard{
    Csi.standard,
    Ss2.standard,
    Ss3.standard,
    Osc.standard,
    St.standard,
    StringCommand.dcs,
    StringCommand.sos,
    StringCommand.pm,
    StringCommand.apc,
};

pub fn parse(input: []const u8) Result {
    assert(input.len > 0);

    if (input[0] >= 0x80) return parseUtf8(input);
    if (input[0] != 0x1b) {
        return .{ .token = .{ .ground = input[0] }, .consumed = 1 };
    }
    // Surface a lone ESC so an Esc keypress doesn't block forever.
    if (input.len == 1) {
        return .{ .token = .bare_escape, .consumed = 1 };
    }
    for (standards) |s| {
        if (s.introducer == input[1]) return s.parse(input);
    }
    // ESC <printable> -- xterm Alt+<c>; introducer bytes already dispatched above.
    if (input[1] >= 0x20 and input[1] <= 0x7E) {
        return .{ .token = .{ .escape_alt = input[1] }, .consumed = 2 };
    }
    // ? ESC then a UTF-8 sequence is Alt with that character; a sequence cut short by the end of
    // `input` waits for more, and a malformed one leaves ESC on its own.
    if (input[1] >= 0x80) {
        const character = parseUtf8(input[1..]);
        const codepoint = (character.token orelse return .{ .token = null, .consumed = 0 }).ground;
        if (codepoint == std.unicode.replacement_character and character.consumed == 1) {
            return .{ .token = .bare_escape, .consumed = 1 };
        }
        return .{ .token = .{ .escape_alt = codepoint }, .consumed = 1 + character.consumed };
    }
    // Malformed: swallow so the editor still makes progress.
    return .{ .token = .bare_escape, .consumed = 1 };
}

/// The UTF-8 sequence `input` starts with as one ground codepoint. A sequence cut short by the
/// end of `input` waits for more, and a malformed one yields U+FFFD for its first byte.
fn parseUtf8(input: []const u8) Result {
    assert(input[0] >= 0x80);
    const malformed: Result = .{
        .token = .{ .ground = std.unicode.replacement_character },
        .consumed = 1,
    };
    const sequence_len = std.unicode.utf8ByteSequenceLength(input[0]) catch return malformed;
    assert(sequence_len >= 2);

    if (input.len < sequence_len) {
        // ? A byte other than a continuation byte ends the sequence short, so more input can't
        // complete it.
        for (input[1..]) |byte| {
            if (byte & 0b1100_0000 != 0b1000_0000) return malformed;
        }
        return .{ .token = null, .consumed = 0 };
    }
    const codepoint = switch (sequence_len) {
        2 => std.unicode.utf8Decode2(input[0..2].*),
        3 => std.unicode.utf8Decode3(input[0..3].*),
        4 => std.unicode.utf8Decode4(input[0..4].*),
        else => unreachable,
    } catch return malformed;
    return .{ .token = .{ .ground = codepoint }, .consumed = sequence_len };
}

test "parse: bare ground byte" {
    const r = parse("a");
    try std.testing.expect(r.token.? == .ground);
    try std.testing.expectEqual(@as(u21, 'a'), r.token.?.ground);
    try std.testing.expectEqual(@as(u32, 1), r.consumed);
}

test "parse: a UTF-8 sequence is one ground codepoint" {
    const two = parse("\xc3\xa9x");
    try std.testing.expectEqual(@as(u21, 0xe9), two.token.?.ground);
    try std.testing.expectEqual(@as(u32, 2), two.consumed);

    const four = parse("\xf0\x9f\x98\x80");
    try std.testing.expectEqual(@as(u21, 0x1f600), four.token.?.ground);
    try std.testing.expectEqual(@as(u32, 4), four.consumed);
}

test "parse: a UTF-8 sequence cut short by the input waits for more" {
    const r = parse("\xe2\x82");
    try std.testing.expect(r.token == null);
    try std.testing.expectEqual(@as(u32, 0), r.consumed);
}

test "parse: malformed UTF-8 yields U+FFFD for one byte" {
    const continuation = parse("\xa9a");
    try std.testing.expectEqual(std.unicode.replacement_character, continuation.token.?.ground);
    try std.testing.expectEqual(@as(u32, 1), continuation.consumed);

    const interrupted = parse("\xc3a");
    try std.testing.expectEqual(std.unicode.replacement_character, interrupted.token.?.ground);
    try std.testing.expectEqual(@as(u32, 1), interrupted.consumed);

    const overlong = parse("\xc0\x80");
    try std.testing.expectEqual(std.unicode.replacement_character, overlong.token.?.ground);
    try std.testing.expectEqual(@as(u32, 1), overlong.consumed);
}

test "parse: bare ESC alone" {
    const r = parse("\x1b");
    try std.testing.expect(r.token.? == .bare_escape);
    try std.testing.expectEqual(@as(u32, 1), r.consumed);
}

test "parse: escape_alt encoding ESC a" {
    const r = parse("\x1ba");
    try std.testing.expect(r.token.? == .escape_alt);
    try std.testing.expectEqual(@as(u21, 'a'), r.token.?.escape_alt);
}

test "parse: ESC then a UTF-8 sequence is Alt with its character" {
    const whole = parse("\x1b\xc3\xa9x");
    try std.testing.expectEqual(@as(u21, 0xe9), whole.token.?.escape_alt);
    try std.testing.expectEqual(@as(u32, 3), whole.consumed);

    const cut = parse("\x1b\xc3");
    try std.testing.expect(cut.token == null);
    try std.testing.expectEqual(@as(u32, 0), cut.consumed);

    const malformed = parse("\x1b\xffx");
    try std.testing.expect(malformed.token.? == .bare_escape);
    try std.testing.expectEqual(@as(u32, 1), malformed.consumed);
}

test "parse: CSI A (legacy arrow up)" {
    const r = parse("\x1b[A");
    try std.testing.expect(r.token.? == .csi);
    try std.testing.expectEqual(@as(u8, 'A'), r.token.?.csi.final);
    try std.testing.expectEqual(@as(u32, 0), r.token.?.csi.params_count);
}

test "parse: CSI 1;2A (modified arrow)" {
    const r = parse("\x1b[1;2A");
    try std.testing.expect(r.token.? == .csi);
    const csi = r.token.?.csi;
    try std.testing.expectEqual(@as(u8, 'A'), csi.final);
    try std.testing.expectEqual(@as(u32, 2), csi.params_count);
    try std.testing.expectEqual(@as(u32, 1), csi.params[0]);
    try std.testing.expectEqual(@as(u32, 2), csi.params[1]);
}

test "parse: CSI 13;2u (progressive Shift+Enter)" {
    const r = parse("\x1b[13;2u");
    try std.testing.expect(r.token.? == .csi);
    const csi = r.token.?.csi;
    try std.testing.expectEqual(@as(u8, 'u'), csi.final);
    try std.testing.expectEqual(@as(u32, 13), csi.params[0]);
    try std.testing.expectEqual(@as(u32, 2), csi.params[1]);
}

test "parse: CSI with sub-parameter 1:5u" {
    const r = parse("\x1b[1:5u");
    try std.testing.expect(r.token.? == .csi);
    const csi = r.token.?.csi;
    try std.testing.expectEqual(@as(u32, 1), csi.params_count);
    try std.testing.expectEqual(@as(u32, 1), csi.params[0]);
    try std.testing.expectEqual(@as(u32, 1), csi.subparams_count[0]);
    try std.testing.expectEqual(@as(u32, 5), csi.subparams[0][0]);
}

test "parse: CSI ?u (private intermediate)" {
    const r = parse("\x1b[?u");
    try std.testing.expect(r.token.? == .csi);
    const csi = r.token.?.csi;
    try std.testing.expectEqual(@as(u8, 'u'), csi.final);
    try std.testing.expect(csi.hasIntermediate('?'));
}

test "parse: SS3 A (legacy F1-key family arrow)" {
    const r = parse("\x1bOA");
    try std.testing.expect(r.token.? == .ss3);
    try std.testing.expectEqual(@as(u8, 'A'), r.token.?.ss3.final);
}

test "parse: incomplete CSI returns null token" {
    const r = parse("\x1b[1;");
    try std.testing.expect(r.token == null);
    try std.testing.expectEqual(@as(u32, 0), r.consumed);
}

test "parse: OSC terminated by BEL" {
    const r = parse("\x1b]0;title\x07");
    try std.testing.expect(r.token.? == .osc);
    try std.testing.expectEqualStrings("0;title", r.token.?.osc);
}

test "parse: OSC terminated by ST (ESC \\)" {
    const r = parse("\x1b]52;c;abc\x1b\\");
    try std.testing.expect(r.token.? == .osc);
    try std.testing.expectEqualStrings("52;c;abc", r.token.?.osc);
}

test "parse: missing primary param defaults to 0 (CSI ;2u)" {
    const r = parse("\x1b[;2u");
    try std.testing.expect(r.token.? == .csi);
    const csi = r.token.?.csi;
    try std.testing.expectEqual(@as(u32, 2), csi.params_count);
    try std.testing.expectEqual(@as(u32, 0), csi.params[0]);
    try std.testing.expectEqual(@as(u32, 2), csi.params[1]);
}

test "parse: DCS payload is consumed and doesn't yield a token" {
    const r = parse("\x1bP1$r\x1b\\");
    try std.testing.expect(r.token == null);
    try std.testing.expect(r.consumed > 0);
}

test "parse: APC payload is consumed and doesn't yield a token" {
    const r = parse("\x1b_Gi=1\x1b\\");
    try std.testing.expect(r.token == null);
    try std.testing.expect(r.consumed > 0);
}
