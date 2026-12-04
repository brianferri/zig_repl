const std = @import("std");
const builtin = @import("builtin");
const Session = @import("Session.zig");
const eval = @import("eval.zig");
const build_options = @import("build_options");

fn sessionNew(source_dir: []const u8) !*Session {
    const zig_lib = build_options.zig_lib;
    return Session.init(std.heap.smp_allocator, zig_lib, build_options.cache_dir, source_dir);
}

test "a line's standard output and standard error land in the session's output" {
    if (builtin.os.tag != .linux) return error.SkipZigTest;

    const session = try sessionNew("repl_session");
    defer session.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    const input =
        \\blk: {
        \\    const linux = @import("std").os.linux;
        \\    _ = linux.write(1, "Hi", 2);
        \\    _ = linux.write(2, "!", 1);
        \\    break :blk @as(u8, 0);
        \\}
    ;
    _ = session.evalExpr(input, &diag) catch |err| {
        std.debug.print("eval failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };

    try std.testing.expectEqualStrings("Hi!", session.sink.buffered());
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

    const failed = eval.report(
        session,
        "blk: { repl_absent(); break :blk @as(u8, 1); }",
        &diag.writer,
    );
    try std.testing.expectError(error.AnalysisFailed, failed);
    const stop = "the operating system doesn't provide the function `repl_absent`";
    try std.testing.expect(std.mem.indexOf(u8, diag.written(), stop) != null);
    try std.testing.expectEqual(lines, session.line_count);
    try std.testing.expectEqual(source_len, session.source.items.len);

    const value = try eval.report(
        session,
        "@as(u8, 2) + 3",
        &diag.writer,
    ) orelse return error.NoValue;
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
    try std.testing.expectError(error.AnalysisFailed, eval.report(session, "1 + 1", &diag.writer));
    try std.testing.expect(std.mem.indexOf(u8, diag.written(), "the session is full") != null);
}

test "two live sessions each have their own declarations, and reset drops them" {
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
