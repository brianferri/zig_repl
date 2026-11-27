const std = @import("std");
const Session = @import("Session.zig");
const eval = @import("eval.zig");
const build_options = @import("build_options");

fn sessionNew(source_dir: []const u8) !*Session {
    const zig_lib = build_options.zig_lib;
    return Session.init(std.heap.smp_allocator, zig_lib, build_options.cache_dir, source_dir);
}

// A direct call to the output intrinsic runs on the runtime plane, reaches the session's handler,
// and lands in the sink the REPL reads back as the line's output.
test "a write-byte intrinsic reaches the handler and fills the session sink" {
    const session = try sessionNew("repl_session");
    defer session.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    _ = session.evalExpr(
        "blk: { __repl_write_byte(2, 72); __repl_write_byte(2, 105); break :blk @as(u8, 0); }",
        &diag,
    ) catch |err| {
        std.debug.print("eval failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };

    try std.testing.expectEqualStrings("Hi", session.sink.buffered());
}

test "report writes what a line prints before returning its value" {
    const session = try sessionNew("repl_session");
    defer session.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    const input =
        \\blk: {
        \\    @import("std").debug.print("Hi {d}!\n", .{42});
        \\    break :blk @as(u8, 7);
        \\}
    ;
    const value = try eval.report(session, input, &diag) orelse return error.NoValue;

    try std.testing.expectEqualStrings("Hi 42!\n", diag.buffered());
    try std.testing.expectEqual(7, value.toUnsignedInt(session.zcu()));
}

test "a function declared again after a reset still runs" {
    const session = try sessionNew("repl_session");
    defer session.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    const input = "fn hi() u8 { @import(\"std\").debug.print(\"hi\\n\", .{}); return 7; } hi()";
    for (0..3) |_| {
        try session.reset();
        diag.end = 0;
        const value = try eval.report(session, input, &diag) orelse {
            std.debug.print("no value:\n{s}\n", .{diag.buffered()});
            return error.NoValue;
        };
        try std.testing.expectEqualStrings("hi\n", diag.buffered());
        try std.testing.expectEqual(7, value.toUnsignedInt(session.zcu()));
    }
}

test "a run the interpreter can't finish leaves the session as it was" {
    const session = try sessionNew("repl_session");
    defer session.deinit();

    var diag: std.Io.Writer.Allocating = .init(std.testing.allocator);
    defer diag.deinit();
    try session.declare("extern fn repl_absent() void;", &diag.writer);
    const lines = session.line_count;
    const source_len = session.source.items.len;

    const failed = try eval.report(session, "blk: { repl_absent(); break :blk @as(u8, 1); }", &diag.writer);
    try std.testing.expectEqual(null, failed);
    try std.testing.expect(std.mem.indexOf(u8, diag.written(), "UnhandledExtern") != null);
    try std.testing.expectEqual(lines, session.line_count);
    try std.testing.expectEqual(source_len, session.source.items.len);

    const value = try eval.report(session, "@as(u8, 2) + 3", &diag.writer) orelse return error.NoValue;
    try std.testing.expectEqual(5, value.toUnsignedInt(session.zcu()));
}

test "a full session reports it in place of evaluating" {
    const session = try sessionNew("repl_session");
    defer session.deinit();

    // ? Filling the session line by line takes thousands of updates; the count is what the
    // check reads.
    const lines = session.line_count;
    session.line_count = Session.lines_max;
    defer session.line_count = lines;

    var diag: std.Io.Writer.Allocating = .init(std.testing.allocator);
    defer diag.deinit();
    try std.testing.expectEqual(null, try eval.report(session, "1 + 1", &diag.writer));
    try std.testing.expect(std.mem.indexOf(u8, diag.written(), "the session is full") != null);
}

test "two live sessions keep their own declarations, and reset drops them" {
    const first = try sessionNew("repl_session");
    defer first.deinit();
    const second = try sessionNew("repl_session_second");
    defer second.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    try first.declare("const x: u8 = 1;", &diag);
    try second.declare("const x: u8 = 2;", &diag);

    const first_x = try first.evalExpr("x", &diag);
    const second_x = try second.evalExpr("x", &diag);
    try std.testing.expectEqual(1, first_x.toUnsignedInt(first.zcu()));
    try std.testing.expectEqual(2, second_x.toUnsignedInt(second.zcu()));

    try second.reset();
    try second.declare("const x: u8 = 3;", &diag);
    const reset_x = try second.evalExpr("x", &diag);
    try std.testing.expectEqual(3, reset_x.toUnsignedInt(second.zcu()));
    try std.testing.expectEqualStrings("", diag.buffered());
}
