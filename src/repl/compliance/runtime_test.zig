//! Lines that read a container-level `var` run in the interpreter (see `Session.evalRuntime`). Each
//! case's oracle folds the same computation at comptime, so a runtime result must match what the
//! compiler computes. The few cases comptime can't evaluate, such as an allocator over a byte
//! buffer, state their rendering.

const std = @import("std");
const compliance = @import("../compliance.zig");

const a = std.testing.allocator;

test "compliance: runtime integer arithmetic matches comptime folding" {
    const n: u32 = 100;
    const s: i32 = -7;
    try compliance.check(a, &.{
        .{ .src = &.{ "var n: u32 = 100;", "n >> 2" }, .want = compliance.want(n >> 2) },
        .{ .src = &.{ "var n: u32 = 100;", "n << 3" }, .want = compliance.want(n << 3) },
        .{
            .src = &.{ "var s: i32 = -7;", "@divFloor(s, 2)" },
            .want = compliance.want(@divFloor(s, 2)),
        },
        .{
            .src = &.{ "var n: u32 = 100;", "@divExact(n, 4)" },
            .want = compliance.want(@divExact(n, 4)),
        },
        .{ .src = &.{ "var s: i32 = -7;", "@mod(s, 3)" }, .want = compliance.want(@mod(s, 3)) },
        .{ .src = &.{ "var s: i32 = -7;", "-s" }, .want = compliance.want(-s) },
        .{ .src = &.{ "var n: u32 = 100;", "-%n" }, .want = compliance.want(-%n) },
        .{ .src = &.{ "var n: u32 = 100;", "n +| 5" }, .want = compliance.want(n +| 5) },
        .{ .src = &.{ "var n: u32 = 100;", "n -| 500" }, .want = compliance.want(n -| 500) },
        .{
            .src = &.{ "var n: u32 = 100;", "n *| 99999999" },
            .want = compliance.want(n *| 99999999),
        },
        .{
            .src = &.{ "var n: u32 = 100;", "@addWithOverflow(n, 1)" },
            .want = compliance.want(@addWithOverflow(n, 1)),
        },
        .{
            .src = &.{ "var n: u32 = 100;", "@mulWithOverflow(n, 99999999)" },
            .want = compliance.want(@mulWithOverflow(n, 99999999)),
        },
        .{ .src = &.{ "var n: u32 = 100;", "@clz(n)" }, .want = compliance.want(@clz(n)) },
        .{ .src = &.{ "var n: u32 = 100;", "@ctz(n)" }, .want = compliance.want(@ctz(n)) },
        .{
            .src = &.{ "var n: u32 = 100;", "@popCount(n)" },
            .want = compliance.want(@popCount(n)),
        },
        .{
            .src = &.{ "var n: u32 = 100;", "@byteSwap(n)" },
            .want = compliance.want(@byteSwap(n)),
        },
        .{
            .src = &.{ "var n: u32 = 100;", "@bitReverse(n)" },
            .want = compliance.want(@bitReverse(n)),
        },
        .{ .src = &.{ "var n: u32 = 100;", "@min(n, 7)" }, .want = compliance.want(@min(n, 7)) },
        .{ .src = &.{ "var s: i32 = -7;", "@max(s, 2)" }, .want = compliance.want(@max(s, 2)) },
        .{ .src = &.{ "var s: i32 = -7;", "@abs(s)" }, .want = compliance.want(@abs(s)) },
        .{
            .src = &.{ "var n: u32 = 100;", "@as(u8, @intCast(n))" },
            .want = compliance.want(@as(u8, @intCast(n))),
        },
        .{
            .src = &.{ "var n: u32 = 100;", "@as(u64, n) * n" },
            .want = compliance.want(@as(u64, n) * n),
        },
    });
}

test "compliance: runtime float arithmetic matches comptime folding" {
    const x: f64 = 3.75;
    const y: f32 = 2.5;
    const n: u32 = 100;
    try compliance.check(a, &.{
        .{ .src = &.{ "var x: f64 = 3.75;", "@sqrt(x)" }, .want = compliance.want(@sqrt(x)) },
        .{ .src = &.{ "var x: f64 = 3.75;", "@floor(x)" }, .want = compliance.want(@floor(x)) },
        .{ .src = &.{ "var x: f64 = 3.75;", "@ceil(x)" }, .want = compliance.want(@ceil(x)) },
        .{ .src = &.{ "var x: f64 = 3.75;", "@round(x)" }, .want = compliance.want(@round(x)) },
        .{ .src = &.{ "var x: f64 = 3.75;", "@trunc(x)" }, .want = compliance.want(@trunc(x)) },
        .{ .src = &.{ "var x: f64 = 3.75;", "@sin(x)" }, .want = compliance.want(@sin(x)) },
        .{ .src = &.{ "var x: f64 = 3.75;", "@exp(x)" }, .want = compliance.want(@exp(x)) },
        .{ .src = &.{ "var x: f64 = 3.75;", "@log(x)" }, .want = compliance.want(@log(x)) },
        .{ .src = &.{ "var x: f64 = 3.75;", "x / 7" }, .want = compliance.want(x / 7) },
        .{
            .src = &.{ "var x: f64 = 3.75;", "@mulAdd(f64, x, 2, 1)" },
            .want = compliance.want(@mulAdd(f64, x, 2, 1)),
        },
        .{ .src = &.{ "var y: f32 = 2.5;", "y * y" }, .want = compliance.want(y * y) },
        .{
            .src = &.{ "var x: f64 = 3.75;", "var y: f32 = 2.5;", "@as(f32, @floatCast(x)) < y" },
            .want = compliance.want(@as(f32, @floatCast(x)) < y),
        },
        .{ .src = &.{ "var x: f64 = 3.75;", "x == 3.75" }, .want = compliance.want(x == 3.75) },
        .{
            .src = &.{ "var n: u32 = 100;", "@as(f64, @floatFromInt(n))" },
            .want = compliance.want(@as(f64, @floatFromInt(n))),
        },
        .{
            .src = &.{ "var x: f64 = 3.75;", "@as(u32, @intFromFloat(x))" },
            .want = compliance.want(@as(u32, @intFromFloat(x))),
        },
    });
}

test "compliance: runtime vectors build, store and reduce element by element" {
    const n: u32 = 100;
    const y: f32 = 2.5;
    try compliance.check(a, &.{
        .{
            .src = &.{
                "var n: u32 = 100;",
                "blk: { const w: @Vector(4, u32) = .{ 1, 2, 3, n }; break :blk w; }",
            },
            .want = compliance.want(@Vector(4, u32){ 1, 2, 3, n }),
        },
        .{
            .src = &.{
                "var n: u32 = 100;",
                \\blk: {
                \\    var w: @Vector(4, u32) = .{ 1, 2, 3, n };
                \\    w += @splat(1);
                \\    break :blk @reduce(.Add, w);
                \\}
                ,
            },
            .want = compliance.want(blk: {
                var w: @Vector(4, u32) = .{ 1, 2, 3, n };
                w += @splat(1);
                break :blk @reduce(.Add, w);
            }),
        },
        .{
            .src = &.{
                "var y: f32 = 2.5;",
                "blk: { var v: @Vector(4, f32) = .{ 1.5, 2.5, y, 4 }; v = v * v; break :blk v; }",
            },
            .want = compliance.want(blk: {
                var v: @Vector(4, f32) = .{ 1.5, 2.5, y, 4 };
                v = v * v;
                break :blk v;
            }),
        },
        .{
            .src = &.{
                "var n: u32 = 100;",
                \\blk: {
                \\    var b: @Vector(3, bool) = .{ true, n > 50, false };
                \\    b[2] = n > 1;
                \\    break :blk b;
                \\}
                ,
            },
            .want = compliance.want(blk: {
                var b: @Vector(3, bool) = .{ true, n > 50, false };
                b[2] = n > 1;
                break :blk b;
            }),
        },
        .{
            .src = &.{
                "var n: u32 = 100;",
                "blk: { var w: @Vector(4, u32) = @splat(0); w[1] = n; break :blk w; }",
            },
            .want = compliance.want(blk: {
                var w: @Vector(4, u32) = @splat(0);
                w[1] = n;
                break :blk w;
            }),
        },
        .{
            .src = &.{
                "var n: u32 = 100;",
                \\blk: {
                \\    const v: @Vector(4, u32) = .{ n, 2, 3, 4 };
                \\    const w: @Vector(4, u32) = @splat(7);
                \\    break :blk @select(u32, v > w, v, w);
                \\}
                ,
            },
            .want = compliance.want(blk: {
                const v: @Vector(4, u32) = .{ n, 2, 3, 4 };
                const w: @Vector(4, u32) = @splat(7);
                break :blk @select(u32, v > w, v, w);
            }),
        },
        .{
            .src = &.{
                "var n: u32 = 100;",
                \\blk: {
                \\    const v: @Vector(4, u32) = .{ n, 2, 3, 4 };
                \\    break :blk @shuffle(u32, v, undefined, @Vector(4, i32){ 3, 2, 1, 0 });
                \\}
                ,
            },
            .want = compliance.want(blk: {
                const v: @Vector(4, u32) = .{ n, 2, 3, 4 };
                break :blk @shuffle(u32, v, undefined, @Vector(4, i32){ 3, 2, 1, 0 });
            }),
        },
        .{
            .src = &.{
                "var n: u32 = 100;",
                "blk: { const v: @Vector(4, u32) = .{ n, 2, 3, 4 }; break :blk v << @splat(2); }",
            },
            .want = compliance.want(blk: {
                const v: @Vector(4, u32) = .{ n, 2, 3, 4 };
                break :blk v << @splat(2);
            }),
        },
    });
}

test "compliance: runtime memory stores globals, locals, bit fields and pointers in bytes" {
    try compliance.check(a, &.{
        .{
            .src = &.{
                "const std = @import(\"std\");",
                "var arr = [_]u32{ 5, 3, 9, 1, 4 };",
                "blk: { std.mem.sort(u32, &arr, {}, std.sort.asc(u32)); break :blk arr; }",
            },
            .want = compliance.want([_]u32{ 1, 3, 4, 5, 9 }),
        },
        .{
            .src = &.{ "var n: u32 = 1;", "blk: { n += 41; break :blk n; }", "n" },
            .want = compliance.want(@as(u32, 42)),
        },
        .{
            // ? A run that fails puts back every global it wrote.
            .src = &.{
                "var g: u32 = 1;",
                "blk: { g = 5; if (g > 1) @panic(\"stop\"); break :blk g; }",
                "g",
            },
            .want = compliance.want(@as(u32, 1)),
        },
        .{
            .src = &.{
                "const P = bitpack struct { a: u4, b: u4 };",
                "var p: P = .{ .a = 1, .b = 2 };",
                "blk: { const q = &p.b; q.* = 7; break :blk @as(u8, @bitCast(p)); }",
            },
            .want = compliance.want(blk: {
                const P = bitpack struct { a: u4, b: u4 };
                var p: P = .{ .a = 1, .b = 2 };
                const q = &p.b;
                q.* = 7;
                break :blk @as(u8, @bitCast(p));
            }),
        },
        .{
            .src = &.{
                "const U = extern union { p: *const u32, i: usize };",
                "var x: u32 = 5;",
                "blk: { const u: U = .{ .p = &x }; break :blk u.p.*; }",
            },
            .want = compliance.want(@as(u32, 5)),
        },
        .{
            .src = &.{
                "const std = @import(\"std\");",
                "var n: u32 = 100;",
                \\blk: {
                \\    var buf: [4096]u8 = undefined;
                \\    var fba = std.heap.FixedBufferAllocator.init(&buf);
                \\    var list: std.ArrayList(u32) = .empty;
                \\    list.append(fba.allocator(), n) catch unreachable;
                \\    list.append(fba.allocator(), 7) catch unreachable;
                \\    break :blk list.items[0] + list.items[1];
                \\}
                ,
            },
            .rendered = "107",
        },
        .{
            .src = &.{
                "const std = @import(\"std\");",
                "var n: u32 = 100;",
                \\blk: {
                \\    var buf: [8192]u8 = undefined;
                \\    var fba = std.heap.FixedBufferAllocator.init(&buf);
                \\    var map = std.AutoHashMap(u32, u32).init(fba.allocator());
                \\    map.put(n, 1) catch unreachable;
                \\    break :blk map.get(n).?;
                \\}
                ,
            },
            .rendered = "1",
        },
    });
}

test "compliance: runtime control flow, errors, names and atomics" {
    const n: u32 = 100;
    try compliance.check(a, &.{
        .{
            .src = &.{
                "const E = error{ Bad, Worse };",
                "var n: u32 = 100;",
                \\blk: {
                \\    const r: E!u32 = if (n > 50) E.Bad else n;
                \\    break :blk if (r) |v| v else |err| switch (err) {
                \\        E.Bad => @as(u32, 1),
                \\        E.Worse => 2,
                \\    };
                \\}
                ,
            },
            .want = compliance.want(@as(u32, 1)),
        },
        .{
            .src = &.{
                \\fn count(start: u32) u32 {
                \\    var steps: u32 = 0;
                \\    sw: switch (start) {
                \\        0 => {},
                \\        else => |v| {
                \\            steps += 1;
                \\            continue :sw v / 2;
                \\        },
                \\    }
                \\    return steps;
                \\}
                ,
                "var n: u32 = 100;",
                "count(n)",
            },
            .want = compliance.want(blk: {
                var steps: u32 = 0;
                sw: switch (n) {
                    0 => {},
                    else => |v| {
                        steps += 1;
                        continue :sw v / 2;
                    },
                }
                break :blk steps;
            }),
        },
        .{
            .src = &.{
                \\fn atomics(a: u32) u32 {
                \\    var v: u32 = a;
                \\    _ = @atomicRmw(u32, &v, .Add, 5, .seq_cst);
                \\    _ = @cmpxchgStrong(u32, &v, a + 5, 1, .seq_cst, .seq_cst);
                \\    return @atomicLoad(u32, &v, .seq_cst);
                \\}
                ,
                "var n: u32 = 100;",
                "atomics(n)",
            },
            .want = compliance.want(@as(u32, 1)),
        },
        // ? A bitpack struct combines as its backing integer, as the backends run it; Sema's
        // comptime fold of the same call crashes, so the expected value is the backends' result.
        .{
            .src = &.{
                "const Status = bitpack struct(u8) { canceled: bool, waiting: u7 };",
                "var status: Status = .{ .canceled = false, .waiting = 3 };",
                \\blk: {
                \\    const canceled: Status = .{ .canceled = true, .waiting = 0 };
                \\    _ = @atomicRmw(Status, &status, .Or, canceled, .seq_cst);
                \\    break :blk @backingInt(status);
                \\}
                ,
            },
            .rendered = "7",
        },
        .{
            .src = &.{
                "const std = @import(\"std\");",
                "const Color = enum { red, green, blue };",
                "var color: Color = .green;",
                "std.mem.eql(u8, @tagName(color), \"green\")",
            },
            .want = compliance.want(true),
        },
    });
}

test "compliance: runtime page allocations live in the interpreter's memory across lines" {
    const std_import = "const std = @import(\"std\");";
    const page = "std.heap.page_allocator";
    try compliance.check(a, &.{
        .{
            .src = &.{
                std_import,
                "var n: u32 = 100;",
                "blk: { var list: std.ArrayList(u32) = .empty; " ++
                    "defer list.deinit(" ++ page ++ "); " ++
                    "for (0..100) |i| list.append(" ++ page ++ ", @intCast(i)) " ++
                    "catch unreachable; break :blk list.items[99] + n; }",
            },
            .rendered = "199",
        },
        .{
            .src = &.{
                std_import,
                "var n: u32 = 100;",
                "blk: { var arena = std.heap.ArenaAllocator.init(" ++ page ++ "); " ++
                    "defer arena.deinit(); " ++
                    "const s = arena.allocator().alloc(u8, 3) catch unreachable; " ++
                    "@memcpy(s, \"abc\"); break :blk s[1] + n; }",
            },
            .rendered = "198",
        },
        .{
            .src = &.{
                std_import,
                "var list: std.ArrayList(u32) = .empty;",
                "blk: { list.append(" ++ page ++ ", 41) catch unreachable; " ++
                    "break :blk list.items.len; }",
                "list.items[0] + 1",
            },
            .rendered = "42",
        },
        .{
            .src = &.{
                std_import,
                "var list: std.ArrayList(u32) = .empty;",
                "blk: { list.append(" ++ page ++ ", 7) catch unreachable; " ++
                    "break :blk list.items.len; }",
                "blk: { for (0..100) |i| list.append(" ++ page ++ ", @intCast(i)) " ++
                    "catch unreachable; if (list.items.len > 1) @panic(\"x\"); " ++
                    "break :blk list.items.len; }",
                "list.items.len * 10 + list.items[0]",
            },
            .rendered = "17",
        },
        .{
            .src = &.{ std_import, "var n: u32 = 1 << 30;", page ++ ".alloc(u8, n)" },
            .rendered = "error.OutOfMemory",
        },
    });
}

test "compliance: unmapping a page allocation twice stops the run" {
    try compliance.expectDiagnostic(
        a,
        &.{
            "const std = @import(\"std\");",
            "var n: u32 = 4;",
            \\blk: {
            \\    const s = std.heap.page_allocator.alloc(u8, n) catch unreachable;
            \\    std.heap.page_allocator.free(s);
            \\    std.heap.page_allocator.free(s);
            \\    break :blk n;
            \\}
            ,
        },
        "IllegalBehavior",
    );
}

test "compliance: a runtime safety check panics through the session's handler" {
    try compliance.expectDiagnostic(
        a,
        &.{ "var n: u32 = 100;", "n + 4294967295" },
        "panic: integer overflow",
    );
    try compliance.expectDiagnostic(
        a,
        &.{ "var n: u32 = 100;", "n / (n - n)" },
        "panic: division by zero",
    );
    try compliance.expectDiagnostic(
        a,
        &.{ "var n: u32 = 100;", "@as(u8, @intCast(n * 3))" },
        "panic: integer does not fit in destination type",
    );
    try compliance.expectDiagnostic(
        a,
        &.{ "var n: u32 = 100;", "blk: { if (n > 1) @panic(\"boom\"); break :blk n; }" },
        "panic: boom",
    );
}

test "compliance: illegal behavior with runtime safety off stops the run" {
    try compliance.expectDiagnostic(
        a,
        &.{ "var n: u32 = 100;", "blk: { @setRuntimeSafety(false); break :blk n / (n - n); }" },
        "IllegalBehavior",
    );
}
