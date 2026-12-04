const std = @import("std");
const Session = @import("Session.zig");
const build_options = @import("build_options");

/// Prints one byte to standard error through std, the side effect each test reads back: std's own
/// printing reaches the session's output only through the interpreter.
const print_byte_declaration =
    "fn printByte(byte: u8) void { @import(\"std\").debug.print(\"{c}\", .{byte}); }";

/// Declares `printByte` and then each of `declarations` in a fresh session, runs `__repl_input`,
/// and checks that the run printed `expected`.
fn expectRunPrints(comptime declarations: []const []const u8, expected: []const u8) !void {
    const session = try Session.init(
        std.heap.smp_allocator,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    for ([_][]const u8{print_byte_declaration} ++ declarations) |declaration| {
        session.declare(declaration, &diag) catch |err| {
            std.debug.print("declare failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
            return err;
        };
    }
    session.run("__repl_input", &diag) catch |err| {
        std.debug.print("run failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };

    try std.testing.expectEqualStrings(expected, session.sink.buffered());
}

// The real compiler analyzes the body to `Air`, the capture hook feeds it to the interpreter, and
// the walker runs it on the runtime plane, so its output lands in the session's output, which
// comptime folding could never produce.
test "a runtime body executes through the interpreter and reaches the session's output" {
    try expectRunPrints(&.{"pub fn __repl_input() void { printByte(72); }"}, "H");
}

// Calling a Zig function recurses the interpreter into a body the entry only referenced: the callee
// is analyzed and captured along with the entry, and its returned value flows back as the printed
// byte.
test "the interpreter calls a value-returning zig function" {
    try expectRunPrints(&.{
        "fn val() u8 { return 65; }",
        "pub fn __repl_input() void { printByte(val()); }",
    }, "A");
}

// A runtime condition drives a cond_br: the interpreter evaluates the branch and runs only the
// taken arm, so a true condition prints the then-byte and never the else-byte.
test "the interpreter takes the chosen conditional arm" {
    try expectRunPrints(&.{
        "fn cond() bool { return true; }",
        "pub fn __repl_input() void { if (cond()) printByte(89) else printByte(78); }",
    }, "Y");
}

// A var mutated under a runtime branch cannot fold to a constant, so it forces a real
// alloc/store/load round-trip through interpreter memory: the taken branch overwrites the cell, and
// the load observes it.
test "the interpreter round-trips a mutable local through memory" {
    try expectRunPrints(&.{
        "fn cond() bool { return true; }",
        "pub fn __repl_input() void { var x: u8 = 65; if (cond()) x = 66; printByte(x); }",
    }, "B");
}

// Wrapping add and mul on a runtime integer truncate to the type: (32 +% 1) *% 2 is 66, so the run
// prints 'B'.
test "the interpreter computes integer arithmetic" {
    try expectRunPrints(&.{
        "fn val() u8 { return 32; }",
        "pub fn __repl_input() void { var x: u8 = val(); x +%= 1; x *%= 2; printByte(x); }",
    }, "B");
}

// std.debug.print runs through std's own standard error, down to the write system call the
// interpreter services.
test "the interpreter runs std.debug.print" {
    try expectRunPrints(&.{
        "pub fn __repl_input() void { @import(\"std\").debug.print(\"A{d}\", .{7}); }",
    }, "A7");
}

// Indexing a runtime slice reads through its pointer into the backing array: s[0] of "A" is 'A'.
test "the interpreter reads a slice element" {
    try expectRunPrints(&.{
        "fn foo() []const u8 { return \"A\"; }",
        "pub fn __repl_input() void { const s = foo(); printByte(s[0]); }",
    }, "A");
}

// A counting while-loop ties together memory, a comparison, a conditional branch, and loop/repeat:
// it prints 65, 66, 67 as i runs 0..3, so the output is "ABC".
test "the interpreter runs a counting loop" {
    try expectRunPrints(&.{
        "pub fn __repl_input() void { var i: u8 = 0; while (i < 3) : (i += 1) printByte(65 + i); }",
    }, "ABC");
}

// A struct returned by value is built field-by-field through pointers into an undef result slot,
// then a field is read back: field b (66) prints as 'B'. Exercises ret_ptr/ret_load, field
// pointers, undef-aggregate materialization, and agg_field_val.
test "the interpreter builds and reads a struct" {
    try expectRunPrints(&.{
        "const S = struct { a: u8, b: u8 };",
        "fn make() S { return .{ .a = 65, .b = 66 }; }",
        "pub fn __repl_input() void { const s = make(); printByte(s.b); }",
    }, "B");
}

// A pointer to a local is passed across a call boundary and the callee stores through it; the
// caller then observes the mutation, which needs call args to carry pointers.
test "the interpreter passes a pointer a callee writes through" {
    try expectRunPrints(&.{
        "fn bump(p: *u8) void { p.* = 66; }",
        "pub fn __repl_input() void { var x: u8 = undefined; bump(&x); printByte(x); }",
    }, "B");
}
