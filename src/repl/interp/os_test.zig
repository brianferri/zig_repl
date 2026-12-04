//! Lines that reach the operating system the interpreter presents (see `os`), through std's own
//! code. Comptime can't evaluate them, so each case states its rendering.

const std = @import("std");
const builtin = @import("builtin");
const compliance = @import("../compliance.zig");
const Session = @import("../Session.zig");
const eval = @import("../eval.zig");
const build_options = @import("build_options");

const a = std.testing.allocator;

const std_import = "const std = @import(\"std\");";

test "std's allocators map, unmap and remap pages through the system calls" {
    if (builtin.os.tag != .linux) return error.SkipZigTest;

    try compliance.check(a, &.{
        // ? `SmpAllocator` maps slabs aligned past a page, so it unmaps
        // each mapping's head and tail.
        .{
            .src = &.{
                std_import,
                "var n: u32 = 100;",
                \\blk: {
                \\    const allocator = std.heap.smp_allocator;
                \\    const s = allocator.alloc(u32, 100) catch unreachable;
                \\    defer allocator.free(s);
                \\    s[99] = 7;
                \\    break :blk s[99] + n;
                \\}
                ,
            },
            .rendered = "107",
        },
        // ? A list that outgrows its pages has `PageAllocator` remap them.
        .{
            .src = &.{
                std_import,
                "var n: u32 = 0;",
                \\blk: {
                \\    var list: std.ArrayList(u32) = .empty;
                \\    defer list.deinit(std.heap.page_allocator);
                \\    for (0..5000) |i| list.append(
                \\        std.heap.page_allocator,
                \\        @intCast(i),
                \\    ) catch unreachable;
                \\    break :blk list.items[4999] + list.items[1] + n;
                \\}
                ,
            },
            .rendered = "5000",
        },
    });
}

test "a descriptor the process hasn't opened fails as the kernel fails it" {
    if (builtin.os.tag != .linux) return error.SkipZigTest;

    try compliance.check(a, &.{
        .{
            .src = &.{
                std_import,
                "var fd: i32 = 5;",
                "std.os.linux.errno(std.os.linux.write(fd, \"x\", 1)) == .BADF",
            },
            .rendered = "true",
        },
        // ? An undefined argument reaches the kernel as whatever bits it has, as a register would.
        .{
            .src = &.{
                std_import,
                "var fd: i32 = 5;",
                "std.os.linux.errno(std.os.linux.write(fd, undefined, 0)) == .BADF",
            },
            .rendered = "true",
        },
    });
}

test "files are the REPL process's own, through std's file calls" {
    if (builtin.os.tag != .linux) return error.SkipZigTest;

    const round_trip =
        \\blk: {
        \\    const io = std.Io.Threaded.global_single_threaded.io();
        \\    const cwd = std.Io.Dir.cwd();
        \\    const path = ".zig-cache/repl_os_test.txt";
        \\    cwd.writeFile(io, .{ .sub_path = path, .data = "from the host" }) catch unreachable;
        \\    var buffer: [64]u8 = undefined;
        \\    const read = cwd.readFile(io, path, &buffer) catch unreachable;
        \\    break :blk std.mem.eql(u8, read, "from the host") and n == 0;
        \\}
    ;
    try compliance.check(a, &.{.{
        .src = &.{ std_import, "var n: u32 = 0;", round_trip },
        .rendered = "true",
    }});
}

test "a stack trace names each running function and its source line" {
    if (builtin.os.tag != .linux) return error.SkipZigTest;

    try expectOutputContains(&.{
        std_import,
        "var n: u32 = 0;",
        \\fn innermost() void {
        \\    std.debug.dumpCurrentStackTrace(.{ .allow_unsafe_unwind = true });
        \\}
        ,
        "fn outer() void { innermost(); }",
        "blk: { outer(); break :blk n; }",
    }, &.{
        "session.zig:",
        "innermost (root)",
        "outer (root)",
        "std.debug.dumpCurrentStackTrace",
    });
}

test "a stack trace names an inlined function at its line, then its caller at the call" {
    if (builtin.os.tag != .linux) return error.SkipZigTest;

    try expectOutputContains(&.{
        std_import,
        "var n: u32 = 0;",
        \\inline fn inlined() void {
        \\    std.debug.dumpCurrentStackTrace(.{ .allow_unsafe_unwind = true });
        \\}
        ,
        "fn caller() void { inlined(); }",
        "blk: { caller(); break :blk n; }",
    }, &.{
        "inlined (root)",
        "std.debug.dumpCurrentStackTrace",
        "caller (root)",
        "fn caller() void { inlined(); }",
    });
}

test "std's default panic prints its message and a stack trace, then aborts" {
    if (builtin.os.tag != .linux) return error.SkipZigTest;

    try expectOutputContains(&.{
        std_import,
        "var n: u8 = 255;",
        "fn overflow() u8 { return n + 1; }",
        "blk: { break :blk overflow(); }",
    }, &.{
        "panic: integer overflow",
        "overflow (root)",
        "fn overflow() u8 { return n + 1; }",
        "the program was terminated by signal 6 (SIGABRT)",
    });
}

/// Evaluates `lines` in a fresh session and checks that what they print and report contains each
/// of `needles`.
fn expectOutputContains(lines: []const []const u8, needles: []const []const u8) !void {
    const session = try Session.init(
        a,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();

    var output: std.Io.Writer.Allocating = .init(a);
    defer output.deinit();
    for (lines) |line| _ = eval.report(session, line, &output.writer) catch |err| switch (err) {
        // ? The line's reason is in the output the needles are looked for in.
        error.AnalysisFailed => null,
        else => |other| return other,
    };

    for (needles) |needle| {
        if (std.mem.indexOf(u8, output.written(), needle) != null) continue;
        std.debug.print("output did not contain '{s}':\n{s}\n", .{ needle, output.written() });
        return error.TestExpectedOutput;
    }
}

test "exiting ends the run with its status" {
    if (builtin.os.tag != .linux) return error.SkipZigTest;

    try compliance.expectDiagnostic(
        a,
        &.{ std_import, "var status: u8 = 3;", "blk: { std.process.exit(status); break :blk 0; }" },
        "the program exited with status 3",
    );
}

test "a failed run that closes a descriptor an earlier line opened leaves it open" {
    if (builtin.os.tag != .linux) return error.SkipZigTest;

    const session = try Session.init(
        a,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();
    var diag: std.Io.Writer.Allocating = .init(a);
    defer diag.deinit();

    const linux = "std.os.linux";
    _ = try eval.report(session, std_import, &diag.writer);
    _ = try eval.report(session, "var fd: i32 = -1;", &diag.writer);
    const open = "blk: { fd = @intCast(" ++ linux ++ ".openat(" ++ linux ++ ".AT.FDCWD, " ++
        "\"/dev/null\", .{ .ACCMODE = .RDONLY }, 0)); break :blk fd; }";
    _ = try eval.report(session, open, &diag.writer) orelse return error.NoValue;
    const close_then_exit = "blk: { _ = " ++ linux ++ ".close(fd); std.process.exit(1); " ++
        "break :blk 0; }";
    const closed = eval.report(session, close_then_exit, &diag.writer);
    try std.testing.expectError(error.AnalysisFailed, closed);

    const read = "blk: { var byte: [1]u8 = undefined; break :blk " ++ linux ++
        ".read(fd, &byte, 1); }";
    const value = try eval.report(session, read, &diag.writer) orelse return error.NoValue;
    try std.testing.expectEqual(0, value.toUnsignedInt(session.zcu()));
}

test "a close in a run that succeeds returns the kernel's result and frees the descriptor" {
    if (builtin.os.tag != .linux) return error.SkipZigTest;

    const session = try Session.init(
        a,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();
    var diag: std.Io.Writer.Allocating = .init(a);
    defer diag.deinit();

    const linux = "std.os.linux";
    _ = try eval.report(session, std_import, &diag.writer);
    _ = try eval.report(session, "var fd: i32 = -1;", &diag.writer);
    const open = "blk: { fd = @intCast(" ++ linux ++ ".openat(" ++ linux ++ ".AT.FDCWD, " ++
        "\"/dev/null\", .{ .ACCMODE = .RDONLY }, 0)); break :blk fd; }";
    const first = try eval.report(session, open, &diag.writer) orelse return error.NoValue;
    const close = "blk: { break :blk " ++ linux ++ ".close(fd); }";
    const closed = try eval.report(session, close, &diag.writer) orelse return error.NoValue;
    try std.testing.expectEqual(0, closed.toUnsignedInt(session.zcu()));
    const second = try eval.report(session, open, &diag.writer) orelse return error.NoValue;
    try std.testing.expectEqual(
        first.toSignedInt(session.zcu()),
        second.toSignedInt(session.zcu()),
    );
}

test "@trap ends the process with SIGILL, even while the program blocks it" {
    if (builtin.os.tag != .linux) return error.SkipZigTest;

    try compliance.expectDiagnostic(
        a,
        &.{ "var n: u8 = 0;", "blk: { if (n == 0) @trap(); break :blk n; }" },
        "the program was terminated by signal 4 (SIGILL)",
    );
    try compliance.expectDiagnostic(a, &.{
        std_import,
        "var n: u8 = 0;",
        \\blk: {
        \\    var set = std.os.linux.sigfillset();
        \\    _ = std.os.linux.sigprocmask(std.os.linux.SIG.BLOCK, &set, null);
        \\    if (n == 0) @trap();
        \\    break :blk n;
        \\}
        ,
    }, "the program was terminated by signal 4 (SIGILL)");
}

test "@breakpoint ends the process with SIGTRAP when it isn't being debugged" {
    if (builtin.os.tag != .linux) return error.SkipZigTest;

    try compliance.expectDiagnostic(
        a,
        &.{ "var n: u8 = 0;", "blk: { if (n == 0) @breakpoint(); break :blk n; }" },
        "the program was terminated by signal 5 (SIGTRAP)",
    );
}

test "unbounded recursion overflows the stack and ends the process with SIGSEGV" {
    if (builtin.os.tag != .linux) return error.SkipZigTest;

    try compliance.expectDiagnostic(
        a,
        &.{
            "var n: u64 = 0;",
            \\fn deeper(depth: u64) u64 {
            \\    var local: [64]u8 = undefined;
            \\    local[0] = @truncate(depth);
            \\    return deeper(depth + local[0]) + 1;
            \\}
            ,
            "deeper(n)",
        },
        "the program was terminated by signal 11 (SIGSEGV)",
    );
}

test "a signal the program raises runs the handler it installed" {
    if (builtin.os.tag != .linux) return error.SkipZigTest;

    try compliance.check(a, &.{
        .{
            .src = &.{
                std_import,
                "var hits: u32 = 0;",
                "fn onSignal(_: std.posix.SIG) callconv(.c) void { hits += 1; }",
                \\blk: {
                \\    const action: std.posix.Sigaction = .{
                \\        .handler = .{ .handler = onSignal },
                \\        .mask = std.posix.sigemptyset(),
                \\        .flags = 0,
                \\    };
                \\    std.posix.sigaction(.USR1, &action, null);
                \\    std.posix.raise(.USR1) catch unreachable;
                \\    std.posix.raise(.USR1) catch unreachable;
                \\    break :blk hits;
                \\}
                ,
            },
            .rendered = "2",
        },
        // ? An `SA_SIGINFO` handler reads the signal's number and code from its `siginfo_t`;
        // `raise` sends with `tkill`, whose code is `SI_TKILL`, -6.
        .{
            .src = &.{
                std_import,
                "var seen: i32 = 0;",
                \\fn onSignal(
                \\    signal: std.posix.SIG,
                \\    info: *const std.posix.siginfo_t,
                \\    _: ?*anyopaque,
                \\) callconv(.c) void {
                \\    seen = @as(i32, @intCast(@backingInt(signal))) * 100 + info.code;
                \\}
                ,
                \\blk: {
                \\    const action: std.posix.Sigaction = .{
                \\        .handler = .{ .sigaction = onSignal },
                \\        .mask = std.posix.sigemptyset(),
                \\        .flags = std.posix.SA.SIGINFO,
                \\    };
                \\    std.posix.sigaction(.USR2, &action, null);
                \\    std.posix.raise(.USR2) catch unreachable;
                \\    break :blk seen;
                \\}
                ,
            },
            .rendered = "1194",
        },
    });
}

test "the program runs in the REPL's process, so getpid and /proc/self name the same one" {
    if (builtin.os.tag != .linux) return error.SkipZigTest;

    try compliance.check(a, &.{.{
        .src = &.{
            std_import,
            "var n: usize = 0;",
            \\blk: {
            \\    const linux = std.os.linux;
            \\    const fd: i32 = @intCast(linux.openat(linux.AT.FDCWD, "/proc/self/stat", .{}, 0));
            \\    defer _ = linux.close(fd);
            \\    var buffer: [64]u8 = undefined;
            \\    const len = linux.read(fd, &buffer, buffer.len);
            \\    const pid_text = std.mem.sliceTo(buffer[0..len], ' ');
            \\    const pid = std.fmt.parseInt(i32, pid_text, 10) catch unreachable;
            \\    break :blk pid == linux.getpid() and n == 0;
            \\}
            ,
        },
        .rendered = "true",
    }});
}

test "a system call the interpreter doesn't emulate stops the run, naming it" {
    if (builtin.os.tag != .linux) return error.SkipZigTest;

    try compliance.expectDiagnostic(
        a,
        &.{ std_import, "var n: usize = 0;", "std.os.linux.fork() + n" },
        "doesn't emulate system call 57 (fork)",
    );
}
