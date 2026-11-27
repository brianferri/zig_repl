const std = @import("std");
const Session = @import("Session.zig");
const build_options = @import("build_options");

// The real compiler analyzes the body to `Air`, the capture hook feeds it to the interpreter, and
// the walker executes the extern call on the runtime plane -- so the side effect lands in the sink,
// which comptime folding could never produce.
test "a runtime body executes through the interpreter and reaches the sink" {
    const gpa = std.heap.smp_allocator;

    const session = try Session.init(
        gpa,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    session.declare("pub fn __repl_input() void { __repl_write_byte(2, 72); }", &diag) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.run("__repl_input", &diag) catch |err| {
        std.debug.print("run failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };

    try std.testing.expectEqualStrings("H", session.sink.buffered());
}

// Calling a Zig function recurses the interpreter into a body the entry only referenced: the callee
// is analyzed and captured along with the entry, and its returned value flows back as the write
// argument.
test "the interpreter calls a value-returning zig function" {
    const gpa = std.heap.smp_allocator;

    const session = try Session.init(
        gpa,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    session.declare("fn val() u8 { return 65; }", &diag) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.declare("pub fn __repl_input() void { __repl_write_byte(2, val()); }", &diag) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.run("__repl_input", &diag) catch |err| {
        std.debug.print("run failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };

    try std.testing.expectEqualStrings("A", session.sink.buffered());
}

// A runtime condition drives a cond_br: the interpreter evaluates the branch and runs only the taken
// arm, so a true condition writes the then-byte and never the else-byte.
test "the interpreter takes the chosen conditional arm" {
    const gpa = std.heap.smp_allocator;

    const session = try Session.init(
        gpa,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    session.declare("fn cond() bool { return true; }", &diag) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.declare(
        "pub fn __repl_input() void { if (cond()) __repl_write_byte(2, 89) else __repl_write_byte(2, 78); }",
        &diag,
    ) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.run("__repl_input", &diag) catch |err| {
        std.debug.print("run failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };

    try std.testing.expectEqualStrings("Y", session.sink.buffered());
}

// A var mutated under a runtime branch cannot fold to a constant, so it forces a real alloc/store/load
// round-trip through interpreter memory: the taken branch overwrites the cell, and the load observes it.
test "the interpreter round-trips a mutable local through memory" {
    const gpa = std.heap.smp_allocator;

    const session = try Session.init(
        gpa,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    session.declare("fn cond() bool { return true; }", &diag) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.declare(
        "pub fn __repl_input() void { var x: u8 = 65; if (cond()) x = 66; __repl_write_byte(2, x); }",
        &diag,
    ) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.run("__repl_input", &diag) catch |err| {
        std.debug.print("run failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };

    try std.testing.expectEqualStrings("B", session.sink.buffered());
}

// Wrapping add and mul on a runtime integer go through the big-integer path and truncate to the type:
// (32 +% 1) *% 2 is 66, so the write emits 'B'.
test "the interpreter computes integer arithmetic" {
    const gpa = std.heap.smp_allocator;

    const session = try Session.init(
        gpa,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    session.declare("fn val() u8 { return 32; }", &diag) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.declare(
        "pub fn __repl_input() void { var x: u8 = val(); x +%= 1; x *%= 2; __repl_write_byte(2, x); }",
        &diag,
    ) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.run("__repl_input", &diag) catch |err| {
        std.debug.print("run failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };

    try std.testing.expectEqualStrings("B", session.sink.buffered());
}

// The real goal: std.debug.print runs through the injected Io, down to __repl_write_byte, landing in
// the sink. This is the full runtime-I/O path the whole interpreter exists to serve.
test "the interpreter runs std.debug.print" {
    const gpa = std.heap.smp_allocator;

    const session = try Session.init(
        gpa,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    session.declare("pub fn __repl_input() void { @import(\"std\").debug.print(\"A\", .{}); }", &diag) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.run("__repl_input", &diag) catch |err| {
        std.debug.print("run failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };

    try std.testing.expectEqualStrings("A", session.sink.buffered());
}

// Indexing a runtime slice reads through its pointer into the backing array: s[0] of "A" is 'A'.
test "the interpreter reads a slice element" {
    const gpa = std.heap.smp_allocator;

    const session = try Session.init(
        gpa,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    session.declare("fn foo() []const u8 { return \"A\"; }", &diag) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.declare("pub fn __repl_input() void { const s = foo(); __repl_write_byte(2, s[0]); }", &diag) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.run("__repl_input", &diag) catch |err| {
        std.debug.print("run failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };

    try std.testing.expectEqualStrings("A", session.sink.buffered());
}

// A counting while-loop ties together memory, a comparison, a conditional branch, and loop/repeat:
// it writes 65, 66, 67 as i runs 0..3, so the output is "ABC".
test "the interpreter runs a counting loop" {
    const gpa = std.heap.smp_allocator;

    const session = try Session.init(
        gpa,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    session.declare(
        "pub fn __repl_input() void { var i: u8 = 0; while (i < 3) : (i += 1) __repl_write_byte(2, 65 + i); }",
        &diag,
    ) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.run("__repl_input", &diag) catch |err| {
        std.debug.print("run failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };

    try std.testing.expectEqualStrings("ABC", session.sink.buffered());
}

// A struct returned by value is built field-by-field through pointers into an undef result slot, then
// a field is read back: field b (66) reaches the write as 'B'. Exercises ret_ptr/ret_load, field
// pointers, undef-aggregate materialization, and agg_field_val.
test "the interpreter builds and reads a struct" {
    const gpa = std.heap.smp_allocator;

    const session = try Session.init(
        gpa,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    session.declare("const S = struct { a: u8, b: u8 };", &diag) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.declare("fn make() S { return .{ .a = 65, .b = 66 }; }", &diag) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.declare("pub fn __repl_input() void { const s = make(); __repl_write_byte(2, s.b); }", &diag) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.run("__repl_input", &diag) catch |err| {
        std.debug.print("run failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };

    try std.testing.expectEqualStrings("B", session.sink.buffered());
}

// A pointer to a local is passed across a call boundary and the callee stores through it; the caller
// then observes the mutation. This needs call args to carry pointers, not just scalar values.
test "the interpreter passes a pointer a callee writes through" {
    const gpa = std.heap.smp_allocator;

    const session = try Session.init(
        gpa,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    session.declare("fn bump(p: *u8) void { p.* = 66; }", &diag) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.declare(
        "pub fn __repl_input() void { var x: u8 = undefined; bump(&x); __repl_write_byte(2, x); }",
        &diag,
    ) catch |err| {
        std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };
    session.run("__repl_input", &diag) catch |err| {
        std.debug.print("run failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };

    try std.testing.expectEqualStrings("B", session.sink.buffered());
}
