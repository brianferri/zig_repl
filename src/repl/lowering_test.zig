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
