const std = @import("std");
const build_options = @import("build_options");

const codegen = @import("codegen.zig");
const interp = @import("interp.zig");
const lowering = @import("lowering.zig");
const Environment = @import("env.zig").Environment;

const testing = std.testing;

const object_path = ".zig-cache/lowering_out.o";

/// Compiles `source` for x86_64 with the hook recording into a fresh lowering.
fn lower(env: *Environment, source: []const u8) !lowering.Lowering {
    interp.register();
    var recorded: lowering.Lowering = .init(testing.allocator);
    errdefer recorded.deinit();
    lowering.active = &recorded;
    defer lowering.active = null;

    var diag_buffer: [8192]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buffer);
    codegen.compile(
        testing.allocator,
        env,
        build_options.zig_lib,
        build_options.cache_dir,
        .{ .cpu_arch = .x86_64, .os_tag = .linux },
        .Obj,
        source,
        object_path,
        &diag,
    ) catch |err| {
        std.debug.print("codegen failed: {t}\n{s}\n", .{ err, diag.buffered() });
        return err;
    };
    return recorded;
}

fn function(recorded: *const lowering.Lowering, name: []const u8) ?lowering.Function {
    for (recorded.functions.items) |candidate| {
        if (std.mem.eql(u8, candidate.name, name)) return candidate;
    }
    return null;
}

/// The first AIR row whose text contains `needle`.
fn airRow(rows: []const lowering.AirRow, needle: []const u8) ?lowering.AirRow {
    for (rows) |row| if (std.mem.indexOf(u8, row.text, needle) != null) return row;
    return null;
}

fn spanText(source: []const u8, span: ?lowering.Span) []const u8 {
    const found = span orelse return "";
    return source[found.lo..found.hi];
}

const add_source =
    \\export fn add(a: u32, b: u32) u32 {
    \\    return a +% b;
    \\}
;

test "ties each instruction to the one it came from, down to the source" {
    var env = Environment.init(testing.allocator);
    defer env.deinit();
    var recorded = try lower(&env, add_source);
    defer recorded.deinit();

    try testing.expectEqual(1, recorded.functions.items.len);
    const add = function(&recorded, "add").?;

    const add_wrap = airRow(add.air, "add_wrap(").?;
    try testing.expectEqualStrings("a +% b", spanText(add_source, add_wrap.span));
    try testing.expect(add_wrap.zir != null);

    var mir_from_add: usize = 0;
    for (add.mir) |row| {
        if (row.air != add_wrap.id) continue;
        mir_from_add += 1;
        try testing.expectEqualStrings("a +% b", spanText(add_source, row.span));
    }
    try testing.expect(mir_from_add > 0);

    var assembly_from_add: usize = 0;
    for (add.assembly) |row| {
        const mir = row.mir orelse continue;
        for (add.mir) |mir_row| {
            if (mir_row.id == mir and mir_row.air == add_wrap.id) assembly_from_add += 1;
        }
    }
    try testing.expect(assembly_from_add > 0);

    const arg = airRow(add.air, "arg(").?;
    try testing.expectEqualStrings("a", spanText(add_source, arg.span));
}

test "prints an instruction that lowers to nothing as the backend's printer does" {
    var env = Environment.init(testing.allocator);
    defer env.deinit();
    var recorded = try lower(&env, add_source);
    defer recorded.deinit();

    const add = function(&recorded, "add").?;
    const line_marker = for (add.mir) |row| {
        if (std.mem.startsWith(u8, row.text, ".pseudo_dbg_line_")) break row;
    } else return error.TestExpectedLineMarker;
    try testing.expect(line_marker.debug);
    // ? A line marker carries its line and column (see `CodeGen.formatWipMir`).
    try testing.expect(std.mem.indexOf(u8, line_marker.text, ", ") != null);
}

/// `count` exported functions, `add0` to `add{count - 1}`, each adding its own number to its
/// argument.
fn manyFunctionsSource(comptime count: u32) []const u8 {
    comptime var source: []const u8 = "";
    inline for (0..count) |index| {
        source = source ++ std.fmt.comptimePrint(
            "export fn add{0d}(a: u32) u32 {{\n    return a +% {1d};\n}}\n",
            .{ index, 1000 + index },
        );
    }
    return source;
}

test "functions the backend generates at once each get their own rows" {
    const count = 24;
    const source = comptime manyFunctionsSource(count);
    var env = Environment.init(testing.allocator);
    defer env.deinit();
    var recorded = try lower(&env, source);
    defer recorded.deinit();

    try testing.expectEqual(count, recorded.functions.items.len);
    for (0..count) |index| {
        var name_buffer: [8]u8 = undefined;
        const name = try std.fmt.bufPrint(&name_buffer, "add{d}", .{index});
        const recorded_function = function(&recorded, name).?;

        // ? Every row of a function comes from its own body, whose source is its own lines.
        var body_buffer: [32]u8 = undefined;
        const body = try std.fmt.bufPrint(&body_buffer, "a +% {d}", .{1000 + index});
        const add_wrap = airRow(recorded_function.air, "add_wrap(").?;
        try testing.expectEqualStrings(body, spanText(source, add_wrap.span));
        var mir_from_add: usize = 0;
        for (recorded_function.mir) |row| {
            const air = row.air orelse continue;
            try testing.expect(air < recorded_function.air.len);
            if (air != add_wrap.id) continue;
            mir_from_add += 1;
            try testing.expectEqualStrings(body, spanText(source, row.span));
        }
        try testing.expect(mir_from_add > 0);
    }
}

test "an inlined call's instructions take the callee's spans" {
    const source =
        \\inline fn twice(x: u32) u32 {
        \\    return x *% 2;
        \\}
        \\export fn quadruple(a: u32) u32 {
        \\    return twice(twice(a));
        \\}
    ;
    var env = Environment.init(testing.allocator);
    defer env.deinit();
    var recorded = try lower(&env, source);
    defer recorded.deinit();

    try testing.expect(function(&recorded, "twice") == null);
    const quadruple = function(&recorded, "quadruple").?;
    try testing.expect(airRow(quadruple.air, "dbg_inline_block(") != null);
    const mul = airRow(quadruple.air, "mul_wrap(").?;
    try testing.expectEqualStrings("x *% 2", spanText(source, mul.span));
}

test "labels jump targets and leaves functions of other files out" {
    const source =
        \\export fn sum(n: u32) u32 {
        \\    var total: u32 = 0;
        \\    var i: u32 = 0;
        \\    while (i < n) : (i += 1) total +%= i;
        \\    return total +% @import("std").math.rotl(u32, n, 3);
        \\}
    ;
    var env = Environment.init(testing.allocator);
    defer env.deinit();
    var recorded = try lower(&env, source);
    defer recorded.deinit();

    try testing.expectEqual(1, recorded.functions.items.len);
    const sum = function(&recorded, "sum").?;
    var labels: usize = 0;
    for (sum.assembly) |row| {
        if (!std.mem.startsWith(u8, row.text, ".L")) continue;
        try testing.expectEqual(null, row.mir);
        labels += 1;
    }
    try testing.expect(labels > 0);

    const compare = airRow(sum.air, "cmp_lt(").?;
    try testing.expectEqualStrings("i < n", spanText(source, compare.span));
}
