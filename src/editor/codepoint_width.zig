//! The columns a codepoint takes in a terminal, as musl's `wcwidth` measures it (see
//! `lib/libc/musl/src/ctype/wcwidth.c` in the vendored compiler). The build hands this module
//! musl's own tables, `nonspacing.h` and `wide.h`, which are parsed when the module compiles.

const std = @import("std");

/// The codepoints that take no column, such as combining marks, as a two-level bitmap (see `bit`).
const nonspacing = parsed: {
    @setEvalBranchQuota(1_000_000);
    break :parsed parseTable(@embedFile("nonspacing.h"));
};

/// The codepoints that take two columns, East Asian wide and fullwidth ones, as a two-level
/// bitmap (see `bit`).
const wide = parsed: {
    @setEvalBranchQuota(1_000_000);
    break :parsed parseTable(@embedFile("wide.h"));
};

/// The columns `codepoint` takes: 0 for a nonspacing codepoint, 2 for a wide one, and 1 for any
/// other. Null for a control character or a noncharacter, which don't have a width.
pub fn codepointWidth(codepoint: u21) ?u2 {
    const wc: u32 = codepoint;
    if (wc < 0xff) {
        if (((wc + 1) & 0x7f) >= 0x21) return 1;
        return if (wc != 0) null else 0;
    }
    if ((wc & 0xfffeffff) < 0xfffe) {
        if (bit(&nonspacing, wc)) return 0;
        if (bit(&wide, wc)) return 2;
        return 1;
    }
    if ((wc & 0xfffe) == 0xfffe) return null;
    if (wc -% 0x20000 < 0x20000) return 2;
    if (wc == 0xe0001 or wc -% 0xe0020 < 0x5f or wc -% 0xe0100 < 0xef) return 0;
    return 1;
}

/// Whether `wc`'s bit is set in `table`, a two-level bitmap of codepoints below 0x20000: the byte
/// at `wc >> 8` numbers a block of 32 bytes, and the block's 256 bits are the codepoints that
/// share `wc`'s high bits.
fn bit(table: []const u8, wc: u32) bool {
    const block: u32 = table[wc >> 8];
    const byte = table[block * 32 + ((wc & 255) >> 3)];
    return (byte >> @intCast(wc & 7)) & 1 == 1;
}

/// The bytes of a musl table header: decimal numbers separated by commas and whitespace.
fn parseTable(comptime header: []const u8) [tableLen(header)]u8 {
    var bytes: [tableLen(header)]u8 = undefined;
    var numbers = std.mem.tokenizeAny(u8, header, ", \t\r\n");
    var index: usize = 0;
    while (numbers.next()) |number| : (index += 1) {
        bytes[index] = std.fmt.parseInt(u8, number, 10) catch unreachable;
    }
    return bytes;
}

fn tableLen(comptime header: []const u8) usize {
    var numbers = std.mem.tokenizeAny(u8, header, ", \t\r\n");
    var len: usize = 0;
    while (numbers.next() != null) len += 1;
    return len;
}

test "codepointWidth measures ASCII, combining, wide and control codepoints as musl does" {
    try std.testing.expectEqual(@as(?u2, 1), codepointWidth('a'));
    try std.testing.expectEqual(@as(?u2, 1), codepointWidth(0xe9));
    try std.testing.expectEqual(@as(?u2, 0), codepointWidth(0x0301));
    try std.testing.expectEqual(@as(?u2, 2), codepointWidth(0x4e2d));
    try std.testing.expectEqual(@as(?u2, 2), codepointWidth(0x1f600));
    try std.testing.expectEqual(@as(?u2, 2), codepointWidth(0x20000));
    try std.testing.expectEqual(@as(?u2, 0), codepointWidth(0));
    try std.testing.expectEqual(@as(?u2, null), codepointWidth(0x1b));
    try std.testing.expectEqual(@as(?u2, null), codepointWidth(0x85));
    try std.testing.expectEqual(@as(?u2, null), codepointWidth(0xfffe));
}
