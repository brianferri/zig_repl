const std = @import("std");
const assert = std.debug.assert;

pub const Shape = enum { expression, declaration };

pub const Wrapped = struct {
    text: [:0]u8,
    shape: Shape,
    /// Byte offset in `text` where the original user input begins.
    user_offset: u32,
    user_len: u32,

    pub fn deinit(wrapped: *Wrapped, gpa: std.mem.Allocator) void {
        gpa.free(wrapped.text);
        wrapped.* = undefined;
    }

    /// Slice of `text` the user actually typed; diagnostics anchor line/column math against it.
    pub fn userText(wrapped: *const Wrapped) []const u8 {
        assert(wrapped.user_offset + wrapped.user_len <= wrapped.text.len);
        return wrapped.text[wrapped.user_offset..][0..wrapped.user_len];
    }
};

/// Names the expression wrap exposes, shared with Sema so producer and consumer stay in sync.
///
/// The wrap is a runtime function body, not a container `const`: a const initializer is a comptime
/// scope that elides the `block_comptime` markers around comptime-required operands (`@Int` bit width,
/// array length), so only a function body evaluates with the same comptime/runtime boundary as real code.
pub const expression_decl_name: []const u8 = "__repl_input";
pub const expression_value_name: []const u8 = "__repl_value";

const expression_prefix: []const u8 = "fn " ++ expression_decl_name ++ "() void {\n    const " ++ expression_value_name ++ " = (";
const expression_suffix: []const u8 = ");\n    _ = " ++ expression_value_name ++ ";\n}\n";

pub const max_input_bytes: u32 = 16 * 1024;

/// The deepest nesting a source may reach (see `exceedsNestingDepth`). The compiler parses, lowers
/// and analyzes recursively, a level of recursion per level of nesting, and on wasm the engine
/// bounds the stack those calls run on; running out traps the module. Measured on a page's main
/// thread (ReleaseSmall build, 2026-11-23), nested parentheses ran out at depth 1223 in Chromium
/// and 1765 in Firefox, and a `1+1+...` chain at 1339 and 2229 terms; Node matches Chromium, and
/// WebKit evaluated both past 2700. The limit sits at about a fifth of the shallowest of those.
pub const max_nesting_depth: u32 = 256;

/// Whether `source` nests deeper than `max_nesting_depth`. Each open bracket starts a level one
/// deeper than where it opens; within a level, every operator and keyword nests what follows one
/// deeper (a left-deep `1+1+...` chain, a run of `-`, an `else if` ladder) until a `;` or `,` ends
/// the expression. The count is an upper bound on the depth of the parse. Tokenizing keeps brackets
/// inside strings and comments from counting.
pub fn exceedsNestingDepth(
    gpa: std.mem.Allocator,
    source: []const u8,
) std.mem.Allocator.Error!bool {
    const sentinel = try gpa.allocSentinel(u8, source.len, 0);
    defer gpa.free(sentinel);
    @memcpy(sentinel, source);

    // ? A level opens only at a depth within the limit, and its depth is at least its index, so
    // every index stays within the arrays.
    var bases: [max_nesting_depth + 1]u32 = undefined;
    var counts: [max_nesting_depth + 1]u32 = undefined;
    var level: u32 = 0;
    bases[0] = 0;
    counts[0] = 0;

    var tokenizer = std.zig.Tokenizer.init(sentinel);
    while (true) {
        switch (tokenizer.next().tag) {
            .eof => return false,
            .l_paren, .l_brace, .l_bracket => {
                const depth = bases[level] + counts[level] + 1;
                if (depth > max_nesting_depth) return true;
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
                if (bases[level] + counts[level] > max_nesting_depth) return true;
            },
        }
    }
}

/// `keyword_fn` is overloaded: `fn name(...)` is a declaration, but `fn (...) R` is an anonymous fn TYPE
/// expression, so two-token lookahead disambiguates -- an l_paren after `fn` means expression.
fn classify(input: [:0]const u8) Shape {
    assert(input.len > 0);
    assert(input.len <= max_input_bytes);

    // ? A doc comment leads the declaration it documents, so the shape comes from the first token
    // after the doc comments. A plain comment isn't a token, so input of comments alone reaches
    // `eof` and is a declaration, as it is in a source file.
    var tokenizer = std.zig.Tokenizer.init(input);
    const first = first: while (true) {
        const token = tokenizer.next();
        switch (token.tag) {
            .doc_comment, .container_doc_comment => {},
            else => break :first token,
        }
    };
    return switch (first.tag) {
        .keyword_fn => switch (tokenizer.next().tag) {
            .l_paren => .expression,
            else => .declaration,
        },
        // ? `comptime` is overloaded: `comptime { ... }` is a block declaration and
        // `comptime <expr>` is a comptime expression, so a brace after it marks the declaration.
        .keyword_comptime => switch (tokenizer.next().tag) {
            .l_brace => .declaration,
            else => .expression,
        },
        .keyword_const,
        .keyword_var,
        .keyword_pub,
        .keyword_test,
        .keyword_extern,
        .keyword_inline,
        .keyword_noinline,
        .keyword_export,
        .keyword_threadlocal,
        .eof,
        => .declaration,
        else => .expression,
    };
}

/// The shape of `input`, classified from its leading tokens. Allocates a sentinel-terminated copy
/// the tokenizer requires.
pub fn shapeOf(gpa: std.mem.Allocator, input: []const u8) std.mem.Allocator.Error!Shape {
    assert(input.len > 0);
    assert(input.len <= max_input_bytes);
    const sentinel = try gpa.allocSentinel(u8, input.len, 0);
    defer gpa.free(sentinel);
    @memcpy(sentinel, input);
    return classify(sentinel);
}

pub const Split = struct {
    decls: []const u8,
    expr: []const u8,
};

/// A declaration prefix and a trailing expression (`const x = 1; x + 1`,
/// `fn f() u8 { return 1; } f()`), which the REPL runs as two passes so each keeps a contiguous user
/// region under the wrap. The prefix ends at a top-level `;` or at the `}` closing a top-level
/// block, and parses on its own as declarations. Null when a single wrap suffices (lone expression,
/// pure declarations, or a declaration tail); the returned slices point into `input`.
pub fn splitTrailingExpr(gpa: std.mem.Allocator, input: []const u8) std.mem.Allocator.Error!?Split {
    assert(input.len > 0);
    assert(input.len <= max_input_bytes);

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
        // ? The tail is a slice of the sentinel copy, so `classify` reads its first token.
        const tail = sentinel[split_at..];
        if (std.mem.trim(u8, tail, " \t\r\n").len == 0) continue;
        if (classify(tail) == .declaration) return null;

        const decls = std.mem.trim(u8, input[0..split_at], " \t\r\n");
        if (decls.len == 0) return null;
        if (!try parsesAsDeclarations(gpa, decls)) continue;
        return .{ .decls = decls, .expr = std.mem.trim(u8, input[split_at..], " \t\r\n") };
    }
    return null;
}

/// Whether `source` parses as a container's declarations, without parse errors. A container field
/// parses at the top level too (`struct { a: u8 }` reads as a tuple field), but it isn't a
/// declaration.
fn parsesAsDeclarations(gpa: std.mem.Allocator, source: []const u8) std.mem.Allocator.Error!bool {
    const sentinel = try gpa.allocSentinel(u8, source.len, 0);
    defer gpa.free(sentinel);
    @memcpy(sentinel, source);

    var tree = try std.zig.Ast.parse(gpa, sentinel, .{ .mode = .zig });
    defer tree.deinit(gpa);
    if (tree.errors.len != 0) return false;
    for (tree.rootDecls()) |node| {
        switch (tree.nodeTag(node)) {
            .container_field_init, .container_field_align, .container_field => return false,
            else => {},
        }
    }
    return true;
}

pub fn wrap(gpa: std.mem.Allocator, input: []const u8) std.mem.Allocator.Error!Wrapped {
    return wrapWithInjection(gpa, "", input);
}

/// Like `wrap`, but prepends `injection_prefix` at file scope so AstGen sees the named decls in scope.
/// `user_offset` shifts past the prefix so diagnostics still land in the user's frame.
pub fn wrapWithInjection(
    gpa: std.mem.Allocator,
    injection_prefix: []const u8,
    input: []const u8,
) std.mem.Allocator.Error!Wrapped {
    assert(input.len > 0);
    assert(input.len <= max_input_bytes);

    const sentinel_input = try gpa.allocSentinel(u8, input.len, 0);
    defer gpa.free(sentinel_input);
    @memcpy(sentinel_input, input);
    const shape = classify(sentinel_input);

    return switch (shape) {
        .declaration => .{
            .text = try wrapDeclaration(gpa, injection_prefix, input),
            .shape = shape,
            .user_offset = @intCast(injection_prefix.len),
            .user_len = @intCast(input.len),
        },
        .expression => .{
            .text = try wrapExpression(gpa, injection_prefix, input),
            .shape = shape,
            .user_offset = @intCast(injection_prefix.len + expression_prefix.len),
            .user_len = @intCast(input.len),
        },
    };
}

fn wrapExpression(
    gpa: std.mem.Allocator,
    injection_prefix: []const u8,
    input: []const u8,
) std.mem.Allocator.Error![:0]u8 {
    return std.fmt.allocPrintSentinel(
        gpa,
        "{s}{s}{s}{s}",
        .{ injection_prefix, expression_prefix, input, expression_suffix },
        0,
    );
}

fn wrapDeclaration(
    gpa: std.mem.Allocator,
    injection_prefix: []const u8,
    input: []const u8,
) std.mem.Allocator.Error![:0]u8 {
    return std.fmt.allocPrintSentinel(
        gpa,
        "{s}{s}",
        .{ injection_prefix, input },
        0,
    );
}

test "splitTrailingExpr: declarations then a trailing expression" {
    const split = (try splitTrailingExpr(std.testing.allocator, "const x = 1; x + 1")).?;
    try std.testing.expectEqualStrings("const x = 1;", split.decls);
    try std.testing.expectEqualStrings("x + 1", split.expr);
}

test "splitTrailingExpr: multiple declarations precede the expression" {
    const split = (try splitTrailingExpr(std.testing.allocator, "const a = 1; const b = 2; a + b")).?;
    try std.testing.expectEqualStrings("const a = 1; const b = 2;", split.decls);
    try std.testing.expectEqualStrings("a + b", split.expr);
}

test "splitTrailingExpr: a `;` nested in a container body is not a split point" {
    const split = (try splitTrailingExpr(std.testing.allocator, "const S = struct { const k = 1; }; S.k")).?;
    try std.testing.expectEqualStrings("const S = struct { const k = 1; };", split.decls);
    try std.testing.expectEqualStrings("S.k", split.expr);
}

test "splitTrailingExpr: shapes a single wrap handles return null" {
    const gpa = std.testing.allocator;
    try std.testing.expect(try splitTrailingExpr(gpa, "const x = 1;") == null); // pure declaration
    try std.testing.expect(try splitTrailingExpr(gpa, "1 + 2") == null); // pure expression
    try std.testing.expect(try splitTrailingExpr(gpa, "const a = 1; const b = 2;") == null); // trailing decl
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
    const count = max_nesting_depth + 1;

    const parens: [count]u8 = @splat('(');
    try expect(!try exceedsNestingDepth(gpa, parens[0..max_nesting_depth]));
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
