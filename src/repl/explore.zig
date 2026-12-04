//! A source-mapped structured view of one snippet's lowering for the web explorer, as JSON
//! `{ source, ast, zir }`. Each AST node and each ZIR instruction with a position carries its
//! source byte range (see `zir_source`), so the explorer binds a hovered node to the text it spans.
//!
//! The snippet is parsed and lowered as `Prepared` lays it out. A container parse accepts a
//! declaration directly; an expression is wrapped in a declaration first, and its spans are
//! translated back to the original snippet so the byte ranges address the user's text.
//! Declarations followed by an expression are lowered together, the declarations as written and the
//! expression wrapped after them, so the expression's names resolve to them and both show in one
//! outline. The explorer compiles this same source for its later stages (see `lowering`), so its
//! ZIR instructions have the indices this outline gives them.

const std = @import("std");
const compiler = @import("compiler");
const Ast = std.zig.Ast;
const Zir = std.zig.Zir;
const Json = std.json.Stringify;

const front = @import("front.zig");
const InputShape = front.InputShape;
const zir_source = front.zir_source;

/// Maps a parsed span back to the original snippet. Each region is a run of the snippet's bytes
/// copied into the parsed source; a span outside every region (the injected wrapper) is dropped.
pub const View = struct {
    regions: []const Region,

    /// `len` bytes that start at `source` in the parsed source and at `snippet` in the snippet.
    pub const Region = struct { source: u32, snippet: u32, len: u32 };
    pub const Span = struct { start: u32, end: u32 };

    pub fn translate(self: View, span: Span) ?Span {
        for (self.regions) |region| {
            if (span.start < region.source or span.end > region.source + region.len) continue;
            return .{
                .start = span.start - region.source + region.snippet,
                .end = span.end - region.source + region.snippet,
            };
        }
        return null;
    }
};

/// The name of the function an expression is written as (see `InputShape.ExpressionSource`).
const expression_name = "__repl_input";

/// The source a snippet is parsed and compiled as, and the regions of it the snippet's bytes fill:
/// its declarations, and its expression twice, as the function's body and as its result type (see
/// `InputShape.ExpressionSource`).
pub const Prepared = struct {
    src: [:0]u8,
    regions_buffer: [3]View.Region,
    regions_len: u8,
    /// The leading regions, which hold each of the snippet's bytes once.
    syntax_regions_len: u8,

    pub fn deinit(prepared: *Prepared, gpa: std.mem.Allocator) void {
        gpa.free(prepared.src);
        prepared.* = undefined;
    }

    pub fn view(prepared: *const Prepared) View {
        return .{ .regions = prepared.regions_buffer[0..prepared.regions_len] };
    }

    /// The regions the snippet's syntax tree is read from, so each of its nodes appears once.
    pub fn syntaxView(prepared: *const Prepared) View {
        return .{ .regions = prepared.regions_buffer[0..prepared.syntax_regions_len] };
    }
};

pub fn prepare(gpa: std.mem.Allocator, snippet: []const u8) !Prepared {
    if (try InputShape.splitTrailingExpr(gpa, snippet)) |split| {
        const decls_at: u32 = @intCast(@intFromPtr(split.decls.ptr) - @intFromPtr(snippet.ptr));
        const expr_at: u32 = @intCast(@intFromPtr(split.expr.ptr) - @intFromPtr(snippet.ptr));
        return prepareExpression(gpa, split.decls, decls_at, split.expr, expr_at);
    }

    switch (try InputShape.shapeOf(gpa, snippet)) {
        .expression => return prepareExpression(gpa, "", 0, snippet, 0),
        .declaration => {
            const src = try gpa.dupeSentinel(u8, snippet, 0);
            const region: View.Region = .{
                .source = 0,
                .snippet = 0,
                .len = @intCast(snippet.len),
            };
            const regions_buffer: [3]View.Region = .{ region, undefined, undefined };
            return .{
                .src = src,
                .regions_len = 1,
                .syntax_regions_len = 1,
                .regions_buffer = regions_buffer,
            };
        },
    }
}

/// The source of `decls`, at `decls_at` in the snippet, followed on a line of its own by the
/// expression `expr`, at `expr_at`, written as the session writes an expression line.
fn prepareExpression(
    gpa: std.mem.Allocator,
    decls: []const u8,
    decls_at: u32,
    expr: []const u8,
    expr_at: u32,
) !Prepared {
    var expression_source: InputShape.ExpressionSource = try .init(gpa, expression_name, expr);
    defer expression_source.deinit(gpa);
    const pieces: []const []const u8 = &.{ decls, "\n", expression_source.text };
    const src = try std.mem.concatWithSentinel(gpa, u8, pieces, 0);
    const expression_at: u32 = @intCast(decls.len + 1);
    const result_at = expression_at + expression_source.expr_starts[0];
    const body_at = expression_at + expression_source.expr_starts[1];
    const expr_len: u32 = @intCast(expr.len);
    return .{ .src = src, .regions_len = 3, .syntax_regions_len = 2, .regions_buffer = .{
        .{ .source = 0, .snippet = decls_at, .len = @intCast(decls.len) },
        .{ .source = body_at, .snippet = expr_at, .len = expr_len },
        .{ .source = result_at, .snippet = expr_at, .len = expr_len },
    } };
}

/// Outlines `snippet` as JSON `{ source, ast, zir }`. The arrays are empty on a parse failure; the
/// zir array is empty when lowering reports compile errors.
pub fn writeJson(gpa: std.mem.Allocator, snippet: []const u8, w: *std.Io.Writer) !void {
    const deep = try InputShape.exceedsNestingDepth(gpa, snippet);
    if (deep) return emitEmpty(w, "input " ++ InputShape.nesting_depth_exceeded);

    var prepared = try prepare(gpa, snippet);
    defer prepared.deinit(gpa);
    return emit(gpa, w, snippet, &prepared);
}

/// Parses and lowers the prepared source, emitting the outline for `snippet`: its syntax tree (see
/// `emitAst`) and every ZIR instruction in index order (see `emitZir`).
fn emit(
    gpa: std.mem.Allocator,
    w: *std.Io.Writer,
    snippet: []const u8,
    prepared: *const Prepared,
) !void {
    const src = prepared.src;
    const view = prepared.view();
    var tree = try Ast.parse(gpa, src, .{ .mode = .zig });
    defer tree.deinit(gpa);
    if (tree.errors.len != 0) return emitEmpty(w, "parse error");

    var zir = try std.zig.AstGen.generate(gpa, tree);
    defer zir.deinit(gpa);

    var json: Json = .{ .writer = w, .options = .{ .emit_null_optional_fields = false } };
    try json.beginObject();
    try json.objectField("source");
    try json.write(snippet);

    try json.objectField("ast");
    try json.beginArray();
    try emitAst(gpa, &json, &tree, prepared.syntaxView());
    try json.endArray();

    try json.objectField("zir");
    try json.beginArray();
    if (!zir.hasCompileErrors()) try emitZir(gpa, &json, &tree, zir, view);
    try json.endArray();

    try json.endObject();
}

/// Writes ZIR instruction `inst`, whose source offsets are relative to `base`, as `%N tag(...)`,
/// the line the compiler's ZIR printer gives it (see `print_zir.renderSingleInstruction`).
pub fn renderInstruction(
    gpa: std.mem.Allocator,
    zir: Zir,
    inst: Zir.Inst.Index,
    base: std.zig.Ast.Node.Index,
    writer: *std.Io.Writer,
) !void {
    // ? The printer reads only the file's tree and ZIR. Without a tree it leaves out the source
    // positions, which a row's range shows.
    var file: compiler.Zcu.File = undefined;
    file.tree = null;
    file.zir = zir;
    try compiler.print_zir.renderSingleInstruction(gpa, inst, &file, base, 0, writer);
}

/// Writes each ZIR instruction as `{ id, tag, text, debug, lo, hi }`: its index, its tag, the line
/// the compiler's ZIR printer gives it (see `print_zir.renderSingleInstruction`), whether it only
/// tells the debugger something (see `debugOnly`), and its source range in the snippet, when it
/// has one there.
fn emitZir(gpa: std.mem.Allocator, json: *Json, tree: *const Ast, zir: Zir, view: View) !void {
    const bases = try gpa.alloc(?Ast.Node.Index, zir.instructions.len);
    defer gpa.free(bases);
    @memset(bases, null);
    try compiler.print_zir.visitAll(gpa, zir, .{ .context = bases.ptr, .visit = recordBase });

    var text: std.Io.Writer.Allocating = .init(gpa);
    defer text.deinit();
    const tags = zir.instructions.items(.tag);
    for (bases, tags, 0..) |base_found, tag, index| {
        const inst: Zir.Inst.Index = @fromBackingInt(@intCast(index));
        // ? An instruction the printer doesn't reach isn't in any body, so it doesn't have a span;
        // the printer writes it without source positions, whatever its base.
        const base = base_found orelse .root;
        text.clearRetainingCapacity();
        try renderInstruction(gpa, zir, inst, base, &text.writer);
        try json.beginObject();
        try json.objectField("id");
        try json.write(index);
        try json.objectField("tag");
        try json.write(@tagName(tag));
        try json.objectField("text");
        try json.write(std.mem.trimEnd(u8, text.written(), " "));
        try json.objectField("debug");
        try json.write(debugOnly(zir, inst));
        const parsed = if (base_found) |found_base|
            zir_source.span(zir, tree, found_base, inst)
        else
            null;
        const span = if (parsed) |found|
            view.translate(.{ .start = found.start, .end = found.end })
        else
            null;
        if (span) |found| {
            try json.objectField("lo");
            try json.write(found.start);
            try json.objectField("hi");
            try json.write(found.end);
        }
        try json.endObject();
    }
}

/// Whether `inst` only tells the debugger something: where a statement starts, a variable's name,
/// or an empty statement it can stop on.
fn debugOnly(zir: Zir, inst: Zir.Inst.Index) bool {
    const index = @backingInt(inst);
    return switch (zir.instructions.items(.tag)[index]) {
        .dbg_stmt, .dbg_var_ptr, .dbg_var_val => true,
        .extended => zir.instructions.items(.data)[index].extended.opcode == .dbg_empty_stmt,
        else => false,
    };
}

/// Records the node `inst`'s source offsets are relative to into the bases `context` points to,
/// one per instruction (see `print_zir.Visitor`).
fn recordBase(
    context: *anyopaque,
    inst: Zir.Inst.Index,
    base: Ast.Node.Index,
) std.mem.Allocator.Error!void {
    const bases: [*]?Ast.Node.Index = @ptrCast(@alignCast(context));
    bases[@backingInt(inst)] = base;
}

/// Emit an empty `{ source, ast, zir }` outline, optionally carrying an `error` field for a failure
/// whose outline is empty.
pub fn emitEmpty(w: *std.Io.Writer, message: ?[]const u8) !void {
    const Empty = struct {
        source: []const u8 = "",
        ast: []const u32 = &[_]u32{},
        zir: []const u32 = &[_]u32{},
        @"error": ?[]const u8 = null,
    };
    var json: Json = .{ .writer = w, .options = .{ .emit_null_optional_fields = false } };
    try json.write(Empty{ .@"error" = message });
}

/// Writes every node of `tree` inside the snippet as `{ id, label, lo, hi, children }`. A node's
/// tokens lie within its parent's, so a node's children are the outermost nodes inside its span:
/// sorted by where they start, widest first, the nodes come in the tree's preorder, and each one's
/// parent is the nearest earlier node still containing it. A node of the injected wrapper falls
/// outside the snippet and drops out, leaving its contents as roots.
fn emitAst(gpa: std.mem.Allocator, json: *Json, tree: *const Ast, view: View) !void {
    const Entry = struct { node: Ast.Node.Index, span: View.Span };
    var entries: std.ArrayList(Entry) = .empty;
    defer entries.deinit(gpa);
    // ? Node 0 is the root, which spans the whole source.
    for (1..tree.nodes.len) |index| {
        const node: Ast.Node.Index = @fromBackingInt(@intCast(index));
        const parsed = zir_source.nodeExtent(tree, node);
        const span = view.translate(.{ .start = parsed.start, .end = parsed.end }) orelse continue;
        try entries.append(gpa, .{ .node = node, .span = span });
    }
    std.mem.sort(Entry, entries.items, {}, struct {
        fn lessThan(_: void, a: Entry, b: Entry) bool {
            if (a.span.start != b.span.start) return a.span.start < b.span.start;
            if (a.span.end != b.span.end) return a.span.end > b.span.end;
            return @backingInt(a.node) > @backingInt(b.node);
        }
    }.lessThan);

    // ? The entries whose objects are still open, innermost last.
    var open: std.ArrayList(View.Span) = .empty;
    defer open.deinit(gpa);
    for (entries.items) |entry| {
        while (open.items.len > 0) {
            const parent = open.items[open.items.len - 1];
            if (parent.start <= entry.span.start and entry.span.end <= parent.end) break;
            _ = open.pop();
            try json.endArray();
            try json.endObject();
        }
        try json.beginObject();
        try json.objectField("id");
        try json.write(@backingInt(entry.node));
        try json.objectField("label");
        try json.write(@tagName(tree.nodeTag(entry.node)));
        try json.objectField("lo");
        try json.write(entry.span.start);
        try json.objectField("hi");
        try json.write(entry.span.end);
        try json.objectField("children");
        try json.beginArray();
        try open.append(gpa, entry.span);
    }
    for (open.items) |_| {
        try json.endArray();
        try json.endObject();
    }
}

const testing = std.testing;

const TestAstNode = struct {
    id: u32,
    label: []const u8,
    lo: u32,
    hi: u32,
    children: []TestAstNode,
};
const TestZirNode = struct {
    id: u32,
    tag: []const u8,
    text: []const u8,
    debug: bool,
    lo: ?u32 = null,
    hi: ?u32 = null,
};

fn expectSameSpan(ast: TestAstNode, zir: TestZirNode) !void {
    try testing.expectEqual(ast.lo, zir.lo.?);
    try testing.expectEqual(ast.hi, zir.hi.?);
}

const TestOutline = struct {
    source: []const u8,
    ast: []TestAstNode,
    zir: []TestZirNode,
    @"error": ?[]const u8 = null,
};

fn outlineParsed(snippet: []const u8) !std.json.Parsed(TestOutline) {
    var out: std.Io.Writer.Allocating = .init(testing.allocator);
    defer out.deinit();
    try writeJson(testing.allocator, snippet, &out.writer);
    return std.json.parseFromSlice(TestOutline, testing.allocator, out.written(), .{
        .allocate = .alloc_always,
    });
}

/// The first instruction tagged `tag`, in index order.
fn zirFind(nodes: []const TestZirNode, tag: []const u8) ?TestZirNode {
    for (nodes) |node| if (std.mem.eql(u8, node.tag, tag)) return node;
    return null;
}

test "the compiler's ZIR printer reaches every instruction, a declaration with its own node" {
    const source =
        \\const S = struct {
        \\    x: u32 = 1,
        \\    fn f(a: u32) u32 {
        \\        var b = a;
        \\        b += 1;
        \\        return if (b > 2) b else blk: { defer b = 0; break :blk 3; };
        \\    }
        \\};
        \\comptime {
        \\    _ = S.f(2);
        \\}
    ;
    var tree = try Ast.parse(testing.allocator, source, .{ .mode = .zig });
    defer tree.deinit(testing.allocator);
    var zir = try std.zig.AstGen.generate(testing.allocator, tree);
    defer zir.deinit(testing.allocator);
    try testing.expect(!zir.hasCompileErrors());

    const bases = try testing.allocator.alloc(?Ast.Node.Index, zir.instructions.len);
    defer testing.allocator.free(bases);
    @memset(bases, null);
    try compiler.print_zir.visitAll(
        testing.allocator,
        zir,
        .{ .context = bases.ptr, .visit = recordBase },
    );

    for (bases, 0..) |base, index| {
        if (base == null) std.debug.print("instruction %{d} wasn't reached\n", .{index});
        try testing.expect(base != null);
    }
    for (zir.typeDecls(.main_struct_inst)) |decl_inst| {
        try testing.expectEqual(
            zir.getDeclaration(decl_inst).src_node,
            bases[@backingInt(decl_inst)].?,
        );
    }
}

test "the ZIR lists every instruction in index order with the compiler's printed line" {
    const parsed = try outlineParsed("const x = 40;");
    defer parsed.deinit();
    for (parsed.value.zir, 0..) |node, index| {
        try testing.expectEqual(index, node.id);
        const prefix = try std.fmt.allocPrint(testing.allocator, "%{d} ", .{index});
        defer testing.allocator.free(prefix);
        try testing.expect(std.mem.startsWith(u8, node.text, prefix));
    }
}

test "an expression's outline roots at its operator and binds its ZIR to it by span" {
    const parsed = try outlineParsed("40 * 3 - 1");
    defer parsed.deinit();
    const outline = parsed.value;

    try testing.expectEqualStrings("40 * 3 - 1", outline.source);
    try testing.expectEqual(1, outline.ast.len);
    const root = outline.ast[0];
    try testing.expectEqualStrings("sub", root.label);
    try testing.expectEqualStrings("40 * 3 - 1", outline.source[root.lo..root.hi]);
    const mul = root.children[0];
    try testing.expectEqualStrings("mul", mul.label);
    try testing.expectEqualStrings("40 * 3", outline.source[mul.lo..mul.hi]);

    try expectSameSpan(mul, zirFind(outline.zir, "mul").?);
    try expectSameSpan(root, zirFind(outline.zir, "sub").?);
}

test "the syntax tree holds every node, nested by the spans that contain them" {
    const snippet =
        \\fn f(n: u32) u32 {
        \\    var i: u32 = 0;
        \\    while (i < n) : (i += 1) {}
        \\    return i;
        \\}
    ;
    const parsed = try outlineParsed(snippet);
    defer parsed.deinit();
    const outline = parsed.value;

    try testing.expectEqual(1, outline.ast.len);
    var pending: std.ArrayList(TestAstNode) = .empty;
    defer pending.deinit(testing.allocator);
    try pending.append(testing.allocator, outline.ast[0]);
    var labels: std.StringHashMapUnmanaged(void) = .empty;
    defer labels.deinit(testing.allocator);
    while (pending.pop()) |node| {
        try labels.put(testing.allocator, node.label, {});
        for (node.children) |child| {
            try testing.expect(node.lo <= child.lo and child.hi <= node.hi);
            try pending.append(testing.allocator, child);
        }
    }
    for ([_][]const u8{ "while_cont", "assign_add", "less_than", "simple_var_decl" }) |label| {
        try testing.expect(labels.contains(label));
    }
}

test "every positioned ZIR instruction carries a span, token and line ones included" {
    const snippet =
        \\fn f(a: u32) u32 {
        \\    const b = a +% 1;
        \\    return b;
        \\}
    ;
    const parsed = try outlineParsed(snippet);
    defer parsed.deinit();
    const outline = parsed.value;

    const ret = zirFind(outline.zir, "ret_node").?;
    try testing.expectEqualStrings("return b", snippet[ret.lo.?..ret.hi.?]);
    const add = zirFind(outline.zir, "addwrap").?;
    try testing.expectEqualStrings("a +% 1", snippet[add.lo.?..add.hi.?]);
    // ? A `dbg_stmt` names the token its statement starts at.
    const statement = zirFind(outline.zir, "dbg_stmt").?;
    try testing.expect(statement.lo != null);
}

test "a declaration's outline is the declaration itself" {
    const parsed = try outlineParsed("const x = 40;");
    defer parsed.deinit();

    try testing.expectEqualStrings("simple_var_decl", parsed.value.ast[0].label);
    try testing.expect(zirFind(parsed.value.zir, "int") != null);
}

test "declarations then a trailing expression outline together, the expression after them" {
    const snippet = "const y = 7;\ny * 2";
    const parsed = try outlineParsed(snippet);
    defer parsed.deinit();
    const outline = parsed.value;

    try testing.expectEqual(2, outline.ast.len);
    try testing.expectEqualStrings("simple_var_decl", outline.ast[0].label);
    // ? A declaration's node spans up to its `;` (see `Ast.nodeToSpan`).
    try testing.expectEqualStrings("const y = 7", snippet[outline.ast[0].lo..outline.ast[0].hi]);
    const mul = outline.ast[1];
    try testing.expectEqualStrings("mul", mul.label);
    try testing.expectEqualStrings("y * 2", snippet[mul.lo..mul.hi]);

    try testing.expect(zirFind(outline.zir, "int") != null);
    try expectSameSpan(mul, zirFind(outline.zir, "mul").?);
}
