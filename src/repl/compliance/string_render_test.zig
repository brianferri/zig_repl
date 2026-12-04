const std = @import("std");
const compliance = @import("../compliance.zig");

const a = std.testing.allocator;

// A `u8` array or slice renders in `@compileLog`'s format: a quoted, escaped string, with a
// slice's `[0..len]` range, where `{any}` prints a byte list -- hence `.rendered`.
test "compliance: u8 arrays and slices render as strings" {
    try compliance.check(a, &.{
        .{ .src = &.{"\"hi\""}, .rendered = "\"hi\"" },
        .{ .src = &.{"\"\""}, .rendered = "&.{}" },
        // ? An embedded NUL survives; only the trailing sentinel is dropped.
        .{ .src = &.{"\"a\\tb\\nc\""}, .rendered = "\"a\\tb\\nc\"" },
        .{ .src = &.{"\"\\xff\\x00mid\""}, .rendered = "\"\\xff\\x00mid\"" },
        .{ .src = &.{"\"hi\".*"}, .rendered = "\"hi\".*" },
        .{ .src = &.{ "const arr = [_]u8{ 104, 105 };", "arr" }, .rendered = "\"hi\".*" },
        .{ .src = &.{ "const s: []const u8 = \"hello\";", "s" }, .rendered = "\"hello\"[0..5]" },
        .{ .src = &.{ "const z: [:0]const u8 = \"zt\";", "z" }, .rendered = "\"zt\"[0..2]" },
        .{ .src = &.{"@as([]const u8, \"abc\")"}, .rendered = "\"abc\"[0..3]" },
        // ? A non-`u8` array is untouched: still a positional list, so `.want` matches.
        .{ .src = &.{ "const n = [_]u32{ 1, 2 };", "n" }, .want = compliance.want([_]u32{ 1, 2 }) },
        // ? A single byte is a scalar `u8`, not an array -- an integer, not a string.
        .{ .src = &.{"@as(u8, 65)"}, .want = compliance.want(@as(u8, 65)) },
    });
}

// A `var` in a comptime expression is a comptime var, and a value that points into one can't leave
// comptime ("runtime value contains reference to comptime var").
test "compliance: a slice of a comptime var is rejected as a line's value" {
    try compliance.check(a, &.{
        .{
            .src = &.{"comptime blk: { var arr = [_]u8{ 104, 105 }; break :blk arr[0..2]; }"},
            .reject = true,
        },
        .{
            .src = &.{
                "comptime blk: { var arr = [_]u8{ 104, 105 }; arr[0] = 72; break :blk arr[0..2]; }",
            },
            .reject = true,
        },
        .{
            .src = &.{
                "comptime blk: { var arr = [_]u8{ 1, 2, 3 }; const s: []u8 = &arr; break :blk s; }",
            },
            .reject = true,
        },
        .{
            .src = &.{"comptime blk: { var xs = [_]u32{ 10, 20, 30 }; break :blk xs[1..3]; }"},
            .reject = true,
        },
    });
}

// Floats render through `{d}` with no trailing `.0`. `.rendered` is used because `{any}` switches
// to scientific notation for large magnitudes.
test "compliance: floats render like the compiler's value printer" {
    try compliance.check(a, &.{
        .{ .src = &.{"@as(f64, 4.0)"}, .rendered = "4" },
        .{ .src = &.{"@as(f32, 1.5)"}, .rendered = "1.5" },
        // ? A magnitude whose decimal form overruns any small fixed buffer.
        .{ .src = &.{"1e130"}, .rendered = "1" ++ @as([130]u8, @splat('0')) },
        .{ .src = &.{"@as(f128, 1e300)"}, .rendered = "1" ++ @as([300]u8, @splat('0')) },
    });
}
