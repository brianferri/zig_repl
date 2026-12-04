const std = @import("std");
const assert = std.debug.assert;

pub const Shape = enum { expression, declaration };

/// The declarations an expression line is written as in a session's source, under a name of its
/// own: a function returning the expression, whose body the compiler analyzes as runtime code with
/// every comptime-known part computed, and a `comptime` block taking the function's address, which
/// references the body for analysis (see `Sema.maybeQueueFuncBodyAnalysis`). The expression appears
/// twice, as the function's result type (`@TypeOf`) and as what it returns.
pub const ExpressionSource = struct {
    text: [:0]u8,
    /// Where the expression starts in `text`, in the result type and in the body.
    expr_starts: [2]u32,

    pub fn init(
        gpa: std.mem.Allocator,
        name: []const u8,
        expr: []const u8,
    ) std.mem.Allocator.Error!ExpressionSource {
        const head = try std.fmt.allocPrint(gpa, "pub fn {s}() @TypeOf(", .{name});
        defer gpa.free(head);
        const between = ") { return ";
        const tail = try std.fmt.allocPrint(gpa, "; }}\ncomptime {{ _ = &{s}; }}\n", .{name});
        defer gpa.free(tail);

        const pieces: []const []const u8 = &.{ head, expr, between, expr, tail };
        const text = try std.mem.concatWithSentinel(gpa, u8, pieces, 0);
        const result_start: u32 = @intCast(head.len);
        const body_start: u32 = @intCast(head.len + expr.len + between.len);
        return .{ .text = text, .expr_starts = .{ result_start, body_start } };
    }

    pub fn deinit(source: *ExpressionSource, gpa: std.mem.Allocator) void {
        gpa.free(source.text);
        source.* = undefined;
    }
};

/// The declarations an expression line whose result is comptime-only is written as, under `name`:
/// a declaration's comptime initializer, and a `comptime` block referencing it, so the compiler
/// analyzes it as it does any declaration a file references.
pub fn comptimeExpressionSource(
    gpa: std.mem.Allocator,
    name: []const u8,
    expr: []const u8,
) std.mem.Allocator.Error![]u8 {
    const format = "pub const {0s} = {1s};\ncomptime {{ _ = {0s}; }}\n";
    return std.fmt.allocPrint(gpa, format, .{ name, expr });
}

/// The longest input a line may be, in bytes.
pub const input_bytes_max: u32 = 16 * 1024;

/// Writes why an input of `len` bytes, longer than `input_bytes_max`, is rejected.
pub fn writeInputTooLong(writer: *std.Io.Writer, len: usize) std.Io.Writer.Error!void {
    assert(len > input_bytes_max);
    try writer.print("input too long: {d} bytes (max {d})\n", .{ len, input_bytes_max });
}

/// Why a source that nests deeper than `nesting_depth_max` is rejected, after the name of the
/// source ("input", a file's path).
pub const nesting_depth_exceeded =
    std.fmt.comptimePrint("nests too deeply (max depth {d})", .{nesting_depth_max});

/// The deepest nesting a source may reach (see `exceedsNestingDepth`). The compiler parses, lowers
/// and analyzes recursively, a level of recursion per level of nesting, and on wasm the engine
/// bounds the stack those calls run on; running out traps the module. Measured on a page's main
/// thread (ReleaseSmall build, 2026-11-23), nested parentheses ran out at depth 1223 in Chromium
/// and 1765 in Firefox, and a `1+1+...` chain at 1339 and 2229 terms; Node matches Chromium, and
/// WebKit evaluated both past 2700. The limit sits at about a fifth of the shallowest of those.
pub const nesting_depth_max: u32 = 256;

/// Whether `source` nests deeper than `nesting_depth_max`. Each open bracket starts a level one
/// deeper than where it opens; within a level, every operator and keyword nests what follows one
/// deeper (a left-deep `1+1+...` chain, a run of `-`, an `else if` ladder) until a `;` or `,` ends
/// the expression. The count is an upper bound on the depth of the parse. Brackets inside strings
/// and comments are tokens of their own, so they don't count.
pub fn exceedsNestingDepth(
    gpa: std.mem.Allocator,
    source: []const u8,
) std.mem.Allocator.Error!bool {
    const sentinel = try gpa.allocSentinel(u8, source.len, 0);
    defer gpa.free(sentinel);
    @memcpy(sentinel, source);

    // ? A level opens only at a depth within the limit, and its depth is at least its index, so
    // every index stays within the arrays.
    var bases: [nesting_depth_max + 1]u32 = undefined;
    var counts: [nesting_depth_max + 1]u32 = undefined;
    var level: u32 = 0;
    bases[0] = 0;
    counts[0] = 0;

    var tokenizer = std.zig.Tokenizer.init(sentinel);
    while (true) {
        switch (tokenizer.next().tag) {
            .eof => return false,
            .l_paren, .l_brace, .l_bracket => {
                const depth = bases[level] + counts[level] + 1;
                if (depth > nesting_depth_max) return true;
                assert(level < depth);
                level += 1;
                bases[level] = depth;
                counts[level] = 0;
            },
            .r_paren, .r_brace, .r_bracket => level -|= 1,
            .semicolon, .comma => counts[level] = 0,
            .identifier,
            .number_literal,
            .string_literal,
            .char_literal,
            .multiline_string_literal_line,
            .builtin,
            .doc_comment,
            .container_doc_comment,
            => {},
            else => {
                counts[level] += 1;
                if (bases[level] + counts[level] > nesting_depth_max) return true;
            },
        }
    }
}

/// The shape the parser reads `input` as. Input that parses as a source file's declarations, as
/// written or once a `;` ends it, is declarations, and input that parses as an expression is an
/// expression; declarations come first, so `comptime { ... }` is a comptime block. Input that
/// parses neither way takes the shape the parser reads further into before its first error, so the
/// compiler's error for that shape is where the input breaks.
fn classify(gpa: std.mem.Allocator, input: [:0]const u8) std.mem.Allocator.Error!Shape {
    assert(input.len > 0);
    assert(input.len <= input_bytes_max);

    var declarations = try std.zig.Ast.parse(gpa, input, .{ .mode = .zig });
    defer declarations.deinit(gpa);
    if (isDeclarations(declarations)) return .declaration;

    // * ZON mode parses one expression of the full grammar (see `std.zig.Parse.parseZon`).
    var expression = try std.zig.Ast.parse(gpa, input, .{ .mode = .zon });
    defer expression.deinit(gpa);
    if (expression.errors.len == 0) return .expression;

    const terminated = try std.fmt.allocPrintSentinel(gpa, "{s};", .{input}, 0);
    defer gpa.free(terminated);
    if (try parsesAsDeclarations(gpa, terminated)) return .declaration;

    return if (readTokens(expression) > readTokens(declarations)) .expression else .declaration;
}

/// How many of `tree`'s tokens the parser read before its first error: all of them when it parsed
/// without one.
fn readTokens(tree: std.zig.Ast) usize {
    if (tree.errors.len == 0) return tree.tokens.len;
    const first = tree.errors[0];
    return first.token + @intFromBool(first.token_is_prev);
}

/// The shape of `input` (see `classify`). Allocates the sentinel-terminated copy the parser
/// requires.
pub fn shapeOf(gpa: std.mem.Allocator, input: []const u8) std.mem.Allocator.Error!Shape {
    assert(input.len > 0);
    assert(input.len <= input_bytes_max);
    const sentinel = try gpa.allocSentinel(u8, input.len, 0);
    defer gpa.free(sentinel);
    @memcpy(sentinel, input);
    return classify(gpa, sentinel);
}

pub const Split = struct {
    decls: []const u8,
    expr: []const u8,
};

/// A declaration prefix and a trailing expression (`const x = 1; x + 1`,
/// `fn f() u8 { return 1; } f()`), which the REPL runs as two passes so each has a contiguous user
/// region under the wrap. The prefix ends at a top-level `;` or at the `}` closing a top-level
/// block, and parses on its own as declarations. Null when a single wrap suffices (lone expression,
/// pure declarations, or a declaration tail); the returned slices point into `input`.
pub fn splitTrailingExpr(gpa: std.mem.Allocator, input: []const u8) std.mem.Allocator.Error!?Split {
    assert(input.len > 0);
    assert(input.len <= input_bytes_max);

    const sentinel = try gpa.allocSentinel(u8, input.len, 0);
    defer gpa.free(sentinel);
    @memcpy(sentinel, input);

    // ? The candidate split points sit just past each top-level `;` and each `}` that closes a
    // top-level block. Depth tracks bracketing so a `;` nested in a `struct {...}` body is not read
    // as a statement separator.
    var boundaries: std.ArrayList(usize) = .empty;
    defer boundaries.deinit(gpa);
    var tokenizer = std.zig.Tokenizer.init(sentinel);
    var depth: u32 = 0;
    while (true) {
        const token = tokenizer.next();
        switch (token.tag) {
            .eof => break,
            .l_brace, .l_paren, .l_bracket => depth += 1,
            .r_paren, .r_bracket => if (depth > 0) {
                depth -= 1;
            },
            .r_brace => if (depth > 0) {
                depth -= 1;
                if (depth == 0) try boundaries.append(gpa, token.loc.end);
            },
            .semicolon => if (depth == 0) try boundaries.append(gpa, token.loc.end),
            else => {},
        }
    }

    // ? The split is the last candidate with an expression after it and declarations before it; a
    // later `}` closes a block inside the trailing expression itself, as in `x + blk: { ... }`.
    var index = boundaries.items.len;
    while (index > 0) {
        index -= 1;
        const split_at = boundaries.items[index];
        // ? The tail is a slice of the sentinel copy, so it ends in the sentinel the parser reads.
        const tail = sentinel[split_at..];
        if (std.mem.trim(u8, tail, " \t\r\n").len == 0) continue;
        if (try classify(gpa, tail) == .declaration) return null;

        const decls = std.mem.trim(u8, input[0..split_at], " \t\r\n");
        if (decls.len == 0) return null;
        if (!try parsesAsDeclarations(gpa, decls)) continue;
        return .{ .decls = decls, .expr = std.mem.trim(u8, input[split_at..], " \t\r\n") };
    }
    return null;
}

/// Whether `source` parses as a container's declarations, without parse errors (see
/// `isDeclarations`).
pub fn parsesAsDeclarations(
    gpa: std.mem.Allocator,
    source: []const u8,
) std.mem.Allocator.Error!bool {
    const sentinel = try gpa.allocSentinel(u8, source.len, 0);
    defer gpa.free(sentinel);
    @memcpy(sentinel, source);

    var tree = try std.zig.Ast.parse(gpa, sentinel, .{ .mode = .zig });
    defer tree.deinit(gpa);
    return isDeclarations(tree);
}

/// Whether `tree` parsed without errors into declarations only. A container field parses at the
/// top level too (`struct { a: u8 }` reads as a tuple field), but it isn't a declaration.
fn isDeclarations(tree: std.zig.Ast) bool {
    if (tree.errors.len != 0) return false;
    for (tree.rootDecls()) |node| {
        switch (tree.nodeTag(node)) {
            .container_field_init, .container_field_align, .container_field => return false,
            else => {},
        }
    }
    return true;
}

test "splitTrailingExpr: declarations then a trailing expression" {
    const split = (try splitTrailingExpr(std.testing.allocator, "const x = 1; x + 1")).?;
    try std.testing.expectEqualStrings("const x = 1;", split.decls);
    try std.testing.expectEqualStrings("x + 1", split.expr);
}

test "splitTrailingExpr: multiple declarations precede the expression" {
    const gpa = std.testing.allocator;
    const split = (try splitTrailingExpr(gpa, "const a = 1; const b = 2; a + b")).?;
    try std.testing.expectEqualStrings("const a = 1; const b = 2;", split.decls);
    try std.testing.expectEqualStrings("a + b", split.expr);
}

test "splitTrailingExpr: a `;` nested in a container body is not a split point" {
    const gpa = std.testing.allocator;
    const split = (try splitTrailingExpr(gpa, "const S = struct { const k = 1; }; S.k")).?;
    try std.testing.expectEqualStrings("const S = struct { const k = 1; };", split.decls);
    try std.testing.expectEqualStrings("S.k", split.expr);
}

test "splitTrailingExpr: shapes a single wrap handles return null" {
    const gpa = std.testing.allocator;
    // pure declaration
    try std.testing.expect(try splitTrailingExpr(gpa, "const x = 1;") == null);
    // pure expression
    try std.testing.expect(try splitTrailingExpr(gpa, "1 + 2") == null);
    // trailing decl
    try std.testing.expect(try splitTrailingExpr(gpa, "const a = 1; const b = 2;") == null);
}

test "splitTrailingExpr: a block-bodied declaration ends at its closing brace" {
    const gpa = std.testing.allocator;
    const call = (try splitTrailingExpr(gpa, "fn f() u8 { return 1; } f()")).?;
    try std.testing.expectEqualStrings("fn f() u8 { return 1; }", call.decls);
    try std.testing.expectEqualStrings("f()", call.expr);

    const block = (try splitTrailingExpr(gpa, "const a = 1; blk: { break :blk a; }")).?;
    try std.testing.expectEqualStrings("const a = 1;", block.decls);
    try std.testing.expectEqualStrings("blk: { break :blk a; }", block.expr);
}

test "exceedsNestingDepth: brackets, operator chains and unary runs count as nesting" {
    const gpa = std.testing.allocator;
    const expect = std.testing.expect;
    const count = nesting_depth_max + 1;

    const parens: [count]u8 = @splat('(');
    try expect(!try exceedsNestingDepth(gpa, parens[0..nesting_depth_max]));
    try expect(try exceedsNestingDepth(gpa, &parens));
    const chain: [count][2]u8 = @splat("1+".*);
    try expect(try exceedsNestingDepth(gpa, std.mem.asBytes(&chain)));
    const minus: [count]u8 = @splat('-');
    try expect(try exceedsNestingDepth(gpa, &minus));

    // ? A `,` or `;` ends an expression, so a long list or a run of statements stays shallow.
    const list: [count][7]u8 = @splat("1 + 1, ".*);
    try expect(!try exceedsNestingDepth(gpa, std.mem.asBytes(&list)));
    const statements: [count][11]u8 = @splat("_ = 1 + 1; ".*);
    try expect(!try exceedsNestingDepth(gpa, std.mem.asBytes(&statements)));
    try expect(!try exceedsNestingDepth(gpa, "const s = \"((((((((\"; s"));
}

test "shapeOf: comments take the shape of what follows them, and comments alone declare" {
    const gpa = std.testing.allocator;
    try std.testing.expectEqual(.declaration, try shapeOf(gpa, "/// doc\nconst x = 1;"));
    try std.testing.expectEqual(.declaration, try shapeOf(gpa, "///"));
    try std.testing.expectEqual(.declaration, try shapeOf(gpa, "//! doc"));
    try std.testing.expectEqual(.declaration, try shapeOf(gpa, "// note"));
    try std.testing.expectEqual(.expression, try shapeOf(gpa, "// note\n1 + 1"));
    try std.testing.expect(try splitTrailingExpr(gpa, "const x = 1; // note") == null);
}

test "splitTrailingExpr: a brace inside an expression is not a split point" {
    const gpa = std.testing.allocator;
    try std.testing.expect(try splitTrailingExpr(gpa, "struct { a: u8 }{ .a = 1 }") == null);
    try std.testing.expect(try splitTrailingExpr(gpa, "x + blk: { break :blk 1; }") == null);
    try std.testing.expect(try splitTrailingExpr(gpa, "fn f() void {} comptime {}") == null);
}
