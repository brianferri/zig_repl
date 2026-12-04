const std = @import("std");
const compliance = @import("../compliance.zig");

const a = std.testing.allocator;

test "compliance: overflow-arithmetic builtins return .{ wrapped, overflow }" {
    try compliance.check(a, &.{
        .{
            .src = &.{"@addWithOverflow(@as(u8, 200), @as(u8, 100))[0]"},
            .want = compliance.want(@addWithOverflow(@as(u8, 200), @as(u8, 100))[0]),
        },
        .{
            .src = &.{"@addWithOverflow(@as(u8, 200), @as(u8, 100))[1]"},
            .want = compliance.want(@addWithOverflow(@as(u8, 200), @as(u8, 100))[1]),
        },
        .{
            .src = &.{"@addWithOverflow(@as(u8, 5), @as(u8, 3))[1]"},
            .want = compliance.want(@addWithOverflow(@as(u8, 5), @as(u8, 3))[1]),
        },
        .{
            .src = &.{"@subWithOverflow(@as(u8, 5), @as(u8, 10))[0]"},
            .want = compliance.want(@subWithOverflow(@as(u8, 5), @as(u8, 10))[0]),
        },
        .{
            .src = &.{"@mulWithOverflow(@as(u8, 20), @as(u8, 20))[0]"},
            .want = compliance.want(@mulWithOverflow(@as(u8, 20), @as(u8, 20))[0]),
        },
        .{
            .src = &.{"@mulWithOverflow(@as(u8, 20), @as(u8, 20))[1]"},
            .want = compliance.want(@mulWithOverflow(@as(u8, 20), @as(u8, 20))[1]),
        },
        .{
            .src = &.{"@shlWithOverflow(@as(u8, 64), 2)[0]"},
            .want = compliance.want(@shlWithOverflow(@as(u8, 64), 2)[0]),
        },
        .{
            .src = &.{"@shlWithOverflow(@as(u8, 64), 2)[1]"},
            .want = compliance.want(@shlWithOverflow(@as(u8, 64), 2)[1]),
        },
        .{
            .src = &.{
                \\@addWithOverflow(
                \\    @as(@Vector(2, u8), .{ 200, 5 }),
                \\    @as(@Vector(2, u8), .{ 100, 3 }),
                \\)[0]
                ,
            },
            .want = compliance.want(
                @addWithOverflow(
                    @as(@Vector(2, u8), .{ 200, 5 }),
                    @as(@Vector(2, u8), .{ 100, 3 }),
                )[0],
            ),
        },
        .{
            .src = &.{"@addWithOverflow(@as(u8, 0), @as(u8, 7))[0]"},
            .want = compliance.want(@addWithOverflow(@as(u8, 0), @as(u8, 7))[0]),
        },
    });
}

test "compliance: int/float casts and coercions" {
    try compliance.check(a, &.{
        .{
            .src = &.{"@as(u32, @intCast(@as(u8, 200)))"},
            .want = compliance.want(@as(u32, @intCast(@as(u8, 200)))),
        },
        .{
            .src = &.{"@as(u8, @truncate(@as(u32, 0x1234)))"},
            .want = compliance.want(@as(u8, @truncate(@as(u32, 0x1234)))),
        },
        .{
            .src = &.{"@as(u32, @bitCast(@as(f32, 1.5)))"},
            .want = compliance.want(@as(u32, @bitCast(@as(f32, 1.5)))),
        },
        .{
            .src = &.{"@as(u8, @bitCast(@as(i8, -1)))"},
            .want = compliance.want(@as(u8, @bitCast(@as(i8, -1)))),
        },
        // ? @bitCast to/from a vector routes through the packed-memory serializer.
        .{
            .src = &.{"@as(@Vector(4, u8), @bitCast(@as(u32, 0x04030201)))"},
            .want = compliance.want(@as(@Vector(4, u8), @bitCast(@as(u32, 0x04030201)))),
        },
        .{
            .src = &.{"@as(u32, @bitCast(@as(@Vector(4, u8), @bitCast(@as(u32, 0x04030201)))))"},
            .want = compliance.want(
                @as(u32, @bitCast(@as(@Vector(4, u8), @bitCast(@as(u32, 0x04030201))))),
            ),
        },
        .{ .src = &.{"@as(usize, 100) + 1"}, .want = compliance.want(@as(usize, 100) + 1) },
        .{ .src = &.{"@as(c_int, 5) * 2"}, .want = compliance.want(@as(c_int, 5) * 2) },
        .{
            .src = &.{"@as(u16, 1000) > @as(u8, 200)"},
            .want = compliance.want(@as(u16, 1000) > @as(u8, 200)),
        },
        .{ .src = &.{"@as(f32, 1.5)"}, .want = compliance.want(@as(f32, 1.5)) },
        .{
            .src = &.{"@as(f64, @as(i32, 1000000))"},
            .want = compliance.want(@as(f64, @as(i32, 1000000))),
        },
    });
}

test "compliance: @intFromFloat and @floatFromInt" {
    try compliance.check(a, &.{
        .{
            .src = &.{"@as(i32, @intFromFloat(@as(f64, 3.7)))"},
            .want = compliance.want(@as(i32, @intFromFloat(@as(f64, 3.7)))),
        },
        .{
            .src = &.{"@as(usize, @intFromFloat(@as(f64, 5.9)))"},
            .want = compliance.want(@as(usize, @intFromFloat(@as(f64, 5.9)))),
        },
        .{
            .src = &.{"@as(isize, @intFromFloat(@as(f64, -3.8)))"},
            .want = compliance.want(@as(isize, @intFromFloat(@as(f64, -3.8)))),
        },
        .{
            .src = &.{"@as(c_int, @intFromFloat(@as(f64, 7.2)))"},
            .want = compliance.want(@as(c_int, @intFromFloat(@as(f64, 7.2)))),
        },
        .{
            .src = &.{"@as(f32, @floatFromInt(16777217))"},
            .want = compliance.want(@as(f32, @floatFromInt(16777217))),
        },
    });
}

test "compliance: unary float builtins fold at comptime" {
    try compliance.check(a, &.{
        .{ .src = &.{"@sqrt(@as(f64, 16.0))"}, .want = compliance.want(@sqrt(@as(f64, 16.0))) },
        .{ .src = &.{"@floor(@as(f64, 3.7))"}, .want = compliance.want(@floor(@as(f64, 3.7))) },
        .{ .src = &.{"@ceil(@as(f32, 3.2))"}, .want = compliance.want(@ceil(@as(f32, 3.2))) },
        .{ .src = &.{"@trunc(@as(f64, -3.7))"}, .want = compliance.want(@trunc(@as(f64, -3.7))) },
        .{ .src = &.{"@round(@as(f64, 2.5))"}, .want = compliance.want(@round(@as(f64, 2.5))) },
        .{ .src = &.{"@log2(@as(f64, 8.0))"}, .want = compliance.want(@log2(@as(f64, 8.0))) },
        .{ .src = &.{"@exp2(@as(f64, 3.0))"}, .want = compliance.want(@exp2(@as(f64, 3.0))) },
        .{
            .src = &.{"@sqrt(@as(@Vector(2, f32), .{ 4.0, 9.0 }))[1] == 3.0"},
            .want = compliance.want(@sqrt(@as(@Vector(2, f32), .{ 4.0, 9.0 }))[1] == 3.0),
        },
        .{ .src = &.{"@floor(3.7)"}, .want = compliance.want(@floor(3.7)) },
        .{ .src = &.{"@sqrt(@as(u8, 4))"}, .reject = true },
        .{
            .src = &.{"@TypeOf(@sqrt(@as(f64, undefined))) == f64"},
            .want = compliance.want(@TypeOf(@sqrt(@as(f64, undefined))) == f64),
        },
    });
}

test "compliance: @abs narrows a signed int to unsigned" {
    try compliance.check(a, &.{
        .{ .src = &.{"@abs(@as(i8, -5))"}, .want = compliance.want(@abs(@as(i8, -5))) },
        .{ .src = &.{"@abs(@as(i8, -128))"}, .want = compliance.want(@abs(@as(i8, -128))) },
        .{
            .src = &.{"@TypeOf(@abs(@as(i8, -5))) == u8"},
            .want = compliance.want(@TypeOf(@abs(@as(i8, -5))) == u8),
        },
        .{ .src = &.{"@abs(@as(u8, 5))"}, .want = compliance.want(@abs(@as(u8, 5))) },
        .{ .src = &.{"@abs(@as(f64, -3.5))"}, .want = compliance.want(@abs(@as(f64, -3.5))) },
        .{ .src = &.{"@abs(-7)"}, .want = compliance.want(@abs(-7)) },
        .{
            .src = &.{"@abs(@as(@Vector(2, i8), .{ -3, 4 }))[0]"},
            .want = compliance.want(@abs(@as(@Vector(2, i8), .{ -3, 4 }))[0]),
        },
        .{ .src = &.{"@abs(true)"}, .reject = true },
    });
}

test "compliance: integer bit-count and bit/byte reversal builtins" {
    try compliance.check(a, &.{
        .{ .src = &.{"@clz(@as(u8, 1))"}, .want = compliance.want(@clz(@as(u8, 1))) },
        .{ .src = &.{"@ctz(@as(u8, 8))"}, .want = compliance.want(@ctz(@as(u8, 8))) },
        .{ .src = &.{"@ctz(@as(u8, 0))"}, .want = compliance.want(@ctz(@as(u8, 0))) },
        .{
            .src = &.{"@popCount(@as(u8, 0xff))"},
            .want = compliance.want(@popCount(@as(u8, 0xff))),
        },
        .{ .src = &.{"@popCount(@as(i16, -1))"}, .want = compliance.want(@popCount(@as(i16, -1))) },
        .{
            .src = &.{"@byteSwap(@as(u16, 0x1234))"},
            .want = compliance.want(@byteSwap(@as(u16, 0x1234))),
        },
        .{
            .src = &.{"@byteSwap(@as(u32, 0x11223344))"},
            .want = compliance.want(@byteSwap(@as(u32, 0x11223344))),
        },
        .{
            .src = &.{"@bitReverse(@as(u8, 0b10000000))"},
            .want = compliance.want(@bitReverse(@as(u8, 0b10000000))),
        },
        .{ .src = &.{"@bitReverse(@as(i8, 1))"}, .want = compliance.want(@bitReverse(@as(i8, 1))) },
        .{
            .src = &.{"@clz(@as(@Vector(2, u8), .{ 1, 255 }))[0]"},
            .want = compliance.want(@clz(@as(@Vector(2, u8), .{ 1, 255 }))[0]),
        },
        .{
            .src = &.{"@TypeOf(@clz(@as(@Vector(0, u8), .{}))) == @Vector(0, u4)"},
            .want = compliance.want(@TypeOf(@clz(@as(@Vector(0, u8), .{}))) == @Vector(0, u4)),
        },
        .{ .src = &.{"@byteSwap(@as(u12, 1))"}, .reject = true },
    });
}

test "compliance: intInfo unwraps vectors and classifies non-ints by their own type" {
    try compliance.check(a, &.{
        .{
            .src = &.{"(@as(@Vector(2, u8), .{ 1, 2 }) << @as(@Vector(2, u3), .{ 1, 2 }))[1]"},
            .want = compliance.want(
                (@as(@Vector(2, u8), .{ 1, 2 }) << @as(@Vector(2, u3), .{ 1, 2 }))[1],
            ),
        },
        .{
            .src = &.{"@typeInfo(@Vector(4, u8)) == .vector"},
            .want = compliance.want(@typeInfo(@Vector(4, u8)) == .vector),
        },
        .{
            .src = &.{"@typeInfo([4]u8) == .array"},
            .want = compliance.want(@typeInfo([4]u8) == .array),
        },
        .{
            .src = &.{"@typeInfo(*u8) == .pointer"},
            .want = compliance.want(@typeInfo(*u8) == .pointer),
        },
    });
}

test "compliance: bit_not and negate" {
    try compliance.check(a, &.{
        .{ .src = &.{"~@as(u8, 5)"}, .want = compliance.want(~@as(u8, 5)) },
        .{ .src = &.{"~@as(i32, 100)"}, .want = compliance.want(~@as(i32, 100)) },
        .{ .src = &.{"~true"}, .want = compliance.want(~true) },
        .{
            .src = &.{"~@as(@Vector(2, u8), .{ 1, 254 })"},
            .want = compliance.want(~@as(@Vector(2, u8), .{ 1, 254 })),
        },
        .{ .src = &.{"-%@as(i8, -128)"}, .want = compliance.want(-%@as(i8, -128)) },
        .{ .src = &.{"-@as(i32, 100)"}, .want = compliance.want(-@as(i32, 100)) },
    });
}

// A line is a container-level initializer, where `try` doesn't have a function to return from, so
// the error unions unwrap with `catch unreachable`.
test "compliance: @ptrCast and @alignCast peel a wrapping error-union result type" {
    try compliance.check(a, &.{
        .{
            .src = &.{
                \\blk: {
                \\    var x: u8 = 5;
                \\    const S = struct {
                \\        fn f(p: *u8) error{X}!*u8 {
                \\            return @ptrCast(p);
                \\        }
                \\    };
                \\    break :blk (S.f(&x) catch unreachable).*;
                \\}
                ,
            },
            .want = compliance.want(blk: {
                var x: u8 = 5;
                const S = struct {
                    fn f(p: *u8) error{X}!*u8 {
                        return @ptrCast(p);
                    }
                };
                break :blk (S.f(&x) catch unreachable).*;
            }),
        },
        .{
            .src = &.{
                \\blk: {
                \\    var buf = [_]u8{ 1, 2, 3, 4 };
                \\    const S = struct {
                \\        fn f(p: *[4]u8) error{X}![*]align(1) u8 {
                \\            return @ptrCast(p);
                \\        }
                \\    };
                \\    const q = S.f(&buf) catch unreachable;
                \\    break :blk q[2];
                \\}
                ,
            },
            .want = compliance.want(blk: {
                var buf = [_]u8{ 1, 2, 3, 4 };
                const S = struct {
                    fn f(p: *[4]u8) error{X}![*]align(1) u8 {
                        return @ptrCast(p);
                    }
                };
                const q = S.f(&buf) catch unreachable;
                break :blk q[2];
            }),
        },
        .{
            .src = &.{
                \\blk: {
                \\    var y: u8 = 5;
                \\    const p: *u8 = &y;
                \\    const q: error{X}!?*u8 = @ptrCast(p);
                \\    break :blk (q catch unreachable).?.*;
                \\}
                ,
            },
            .want = compliance.want(blk: {
                var y: u8 = 5;
                const p: *u8 = &y;
                const q: error{X}!?*u8 = @ptrCast(p);
                break :blk (q catch unreachable).?.*;
            }),
        },
    });
}
