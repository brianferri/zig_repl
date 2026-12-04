const std = @import("std");
const compliance = @import("../compliance.zig");

const a = std.testing.allocator;

test "compliance: diagnostics match the compiler's wording" {
    try compliance.expectDiagnostic(
        a,
        &.{"blk: { const arr = [_]u8{ 1, 2, 3 }; break :blk arr[5]; }"},
        "index 5 outside array of length 3",
    );
    try compliance.expectDiagnostic(
        a,
        &.{"@as(u8, 7) / @as(u8, 0)"},
        "division by zero here causes illegal behavior",
    );
    try compliance.expectDiagnostic(
        a,
        &.{"blk: { break :blk @as(i32, -7) % @as(i32, 3); }"},
        "signed integers and floats must use @rem or @mod",
    );
    // ? A comptime-known argument coerces by value; a global's value is only known at runtime, so
    // the line runs as a function body and the callee's return coerces by type.
    try compliance.expectDiagnostic(
        a,
        &.{
            "var g: u32 = 5;",
            "blk: { const S = struct { fn f(x: u32) u8 { return x; } }; break :blk S.f(g); }",
        },
        "expected type 'u8', found 'u32'",
    );
    try compliance.expectDiagnostic(
        a,
        &.{"blk: { const S = struct { fn f(x: u8) u8 { return x; } }; break :blk S.f(1, 2); }"},
        "expected 1 argument(s), found 2",
    );
    // ? An AstGen error on a `var`-decl name must still surface when it leaves the ZIR
    // empty: the var-advisory suppression only applies to an analysable ZIR.
    try compliance.expectDiagnostic(a, &.{"var @\"\\m\";"}, "invalid escape character");
}

test "compliance: comments in a line read the same as in a source file" {
    try compliance.check(a, &.{
        .{
            .src = &.{ "/// The answer, less one.\nconst x = 41;", "x + 1" },
            .want = compliance.want(@as(comptime_int, 42)),
        },
        .{ .src = &.{ "const y = 2; // two", "y" }, .want = compliance.want(@as(comptime_int, 2)) },
        .{ .src = &.{ "// a note", "3" }, .want = compliance.want(@as(comptime_int, 3)) },
        .{ .src = &.{"1 + 2 // three"}, .want = compliance.want(@as(comptime_int, 3)) },
    });
    try compliance.expectDiagnostic(a, &.{"///"}, "unattached documentation comment");
}

test "compliance: a pasted run of documented declarations declares each of them" {
    const pasted =
        \\/// Uniquely identifies a section index across all objects. Each Object has a
        \\/// section_start field. By subtracting that value from this one, the Object section
        \\/// index is obtained.
        \\const SectionIndex = enum(u32) {
        \\    _,
        \\};
        \\
        \\/// Index into object_functions
        \\pub const ObjectFunctionIndex = enum(u32) {
        \\    _,
        \\
        \\    pub fn toOptional(i: ObjectFunctionIndex) OptionalObjectFunctionIndex {
        \\        const result: OptionalObjectFunctionIndex = @enumFromInt(@intFromEnum(i));
        \\        assert(result != .none);
        \\        return result;
        \\    }
        \\};
        \\
        \\/// Index into object_functions, or null.
        \\pub const OptionalObjectFunctionIndex = enum(u32) {
        \\    none = std.math.maxInt(u32),
        \\    _,
        \\
        \\    pub fn unwrap(i: OptionalObjectFunctionIndex) ?ObjectFunctionIndex {
        \\        if (i == .none) return null;
        \\        return @enumFromInt(@intFromEnum(i));
        \\    }
        \\};
    ;
    const imports = .{
        "const std = @import(\"std\");",
        "const assert = std.debug.assert;",
        pasted,
    };
    try compliance.check(a, &.{
        .{
            .src = &(imports ++ .{
                "@intFromEnum(ObjectFunctionIndex.toOptional(@enumFromInt(3)).unwrap().?)",
            }),
            .want = compliance.want(@as(u32, 3)),
        },
        .{
            .src = &(imports ++ .{"OptionalObjectFunctionIndex.none.unwrap() == null"}),
            .want = compliance.want(true),
        },
        .{
            .src = &(imports ++ .{"@sizeOf(SectionIndex)"}),
            .want = compliance.want(@as(comptime_int, 4)),
        },
    });
}

test "compliance: comptime evaluation takes the compiler's branch quota and @setEvalBranchQuota" {
    const loop = "comptime blk: { var i: u32 = 0; while (i < 2000) : (i += 1) {} break :blk i; }";
    try compliance.expectDiagnostic(a, &.{loop}, "evaluation exceeded 1000 backwards branches");

    const raised =
        \\comptime blk: {
        \\    @setEvalBranchQuota(5000);
        \\    var i: u32 = 0;
        \\    while (i < 2000) : (i += 1) {}
        \\    break :blk i;
        \\}
    ;
    try compliance.check(a, &.{.{ .src = &.{raised}, .want = compliance.want(@as(u32, 2000)) }});
}

test "compliance: a run the interpreter can't finish is reported and rolled back" {
    try compliance.expectDiagnostic(
        a,
        &.{ "extern fn repl_absent() void;", "blk: { repl_absent(); break :blk @as(u8, 1); }" },
        "the operating system doesn't provide the function `repl_absent`",
    );
}
