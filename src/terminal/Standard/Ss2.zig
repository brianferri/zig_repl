//! SS2 (Single Shift 2) parser, `ESC N <final>` (ECMA-48 sec 8.3.139). It shifts the next
//! character into the G2 set, which no keyboard protocol sends a key as, so the sequence is
//! consumed and doesn't yield a token.

const std = @import("std");
const assert = std.debug.assert;

const Standard = @import("../Standard.zig");

pub const standard: Standard = .{
    .introducer = 'N',
    .name = "SS2",
    .parse = parse,
};

fn parse(input: []const u8) Standard.Result {
    assert(input.len >= 2);
    assert(input[0] == 0x1b);
    assert(input[1] == 'N');
    if (input.len < 3) return .{ .token = null, .consumed = 0 };
    return .{ .token = null, .consumed = 3 };
}

test "SS2 is consumed and doesn't yield a token" {
    const r = parse("\x1bNP");
    try std.testing.expect(r.token == null);
    try std.testing.expectEqual(3, r.consumed);
}
