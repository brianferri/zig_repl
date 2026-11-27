//! `:dump <expr>` -- the input as the compiler parses and lowers it: its wrapped source, its AST
//! declarations and its ZIR listing. The input is lowered after the session's declarations, as
//! the session evaluates it, so the names it uses resolve; the listing shows the input alone.

const std = @import("std");
const assert = std.debug.assert;

const repl = @import("repl");
const Session = repl.Session;
const Command = @import("Command.zig").Command;
const InputShape = repl.InputShape;
const ZirWalk = repl.ZirWalk;
const ZirSummary = repl.render.ZirSummary;

const Ast = std.zig.Ast;
const Zir = std.zig.Zir;

pub fn command(comptime Ctx: type) Command(Ctx) {
    return .{
        .name = "dump",
        .summary = "Dump AST + ZIR for an expression: :dump <expr>",
        .run = struct {
            fn run(
                ctx: Ctx,
                _: []const Command(Ctx),
                argument: []const u8,
                stdout: *std.Io.Writer,
            ) anyerror!void {
                const session: *Session = if (Ctx == *Session) ctx else ctx.session;
                assert(@intFromPtr(session) != 0);
                assert(@intFromPtr(stdout) != 0);

                const trimmed = std.mem.trim(u8, argument, " \t");
                if (trimmed.len == 0) {
                    try stdout.writeAll("usage: :dump <expression>\n");
                    return;
                }
                if (trimmed.len > InputShape.max_input_bytes) {
                    try stdout.print("input too long: {d} bytes (max {d})\n", .{
                        trimmed.len,
                        InputShape.max_input_bytes,
                    });
                    return;
                }
                if (try InputShape.exceedsNestingDepth(session.gpa, trimmed)) {
                    try stdout.print("input nests too deeply (max depth {d})\n", .{
                        InputShape.max_nesting_depth,
                    });
                    return;
                }

                // ? Route through the same splitter the evaluator uses; wrapping a mixed input as
                // one file would report "file cannot be a tuple".
                if (try InputShape.splitTrailingExpr(session.gpa, trimmed)) |split| {
                    try stdout.writeAll("=== declarations ===\n");
                    try dumpInput(session, split.decls, stdout);
                    try stdout.writeAll("\n=== trailing expression ===\n");
                    try dumpInput(session, split.expr, stdout);
                    return;
                }
                try dumpInput(session, trimmed, stdout);
            }
        }.run,
    };
}

/// Dumps one input unit; the caller splits off a trailing expression.
fn dumpInput(session: *Session, input: []const u8, stdout: *std.Io.Writer) !void {
    const gpa = session.gpa;
    const injection = session.source.items;
    var wrapped = try InputShape.wrapWithInjection(gpa, injection, input);
    defer wrapped.deinit(gpa);

    var tree = try Ast.parse(gpa, wrapped.text, .{ .mode = .zig });
    defer tree.deinit(gpa);
    var zir = try std.zig.AstGen.generate(gpa, tree);
    defer zir.deinit(gpa);

    // ? The session's declarations come first in the lowered source; a node that starts at or
    // after their end belongs to the input.
    const input_start: u32 = @intCast(injection.len);
    try dumpSource(wrapped.text[input_start..], stdout);
    if (zir.hasCompileErrors()) return dumpErrors(gpa, zir, tree, stdout);
    try dumpAst(tree, input_start, stdout);
    try dumpZir(zir, tree, input_start, stdout);
}

fn dumpSource(source: []const u8, stdout: *std.Io.Writer) !void {
    try stdout.print("source (wrapped, {d} bytes):\n  ", .{source.len});
    try stdout.writeAll(source);
}

/// Renders the parse and lowering errors the compiler reports for the input.
fn dumpErrors(gpa: std.mem.Allocator, zir: Zir, tree: Ast, stdout: *std.Io.Writer) !void {
    var wip: std.zig.ErrorBundle.Wip = try .init(gpa);
    defer wip.deinit();
    try wip.addZirErrorMessages(zir, tree, tree.source, "repl");

    var bundle = try wip.toOwnedBundle("");
    defer bundle.deinit(gpa);
    try stdout.writeByte('\n');
    try bundle.renderToWriter(.{}, stdout);
}

fn dumpAst(tree: Ast, input_start: u32, stdout: *std.Io.Writer) !void {
    const root_decls = tree.rootDecls();
    var count: u32 = 0;
    for (root_decls) |node| {
        if (tree.nodeToSpan(node).start >= input_start) count += 1;
    }

    try stdout.print("\nast (root_decls: {d}):\n", .{count});
    var index: u32 = 0;
    for (root_decls) |node| {
        if (tree.nodeToSpan(node).start < input_start) continue;

        const tag = tree.nodeTag(node);
        var idx_buf: [16]u8 = undefined;
        const idx_str = std.fmt.bufPrint(&idx_buf, "[{d}]", .{index}) catch unreachable;
        if (astDeclName(tree, node, tag)) |n| {
            try stdout.print("  {s:<5}{s:<22} {s}\n", .{ idx_str, @tagName(tag), n });
        } else {
            try stdout.print("  {s:<5}{s}\n", .{ idx_str, @tagName(tag) });
        }
        index += 1;
    }
}

/// The decl's identifier, or null for a test or a comptime block.
fn astDeclName(tree: Ast, node: Ast.Node.Index, tag: Ast.Node.Tag) ?[]const u8 {
    return switch (tag) {
        .simple_var_decl,
        .global_var_decl,
        .local_var_decl,
        .aligned_var_decl,
        => name: {
            const main_token = tree.nodeMainToken(node);
            break :name tree.tokenSlice(main_token + 1);
        },
        else => null,
    };
}

fn dumpZir(zir: Zir, tree: Ast, input_start: u32, stdout: *std.Io.Writer) !void {
    try stdout.print("\nzir ({d} instructions, {d} extra words, {d} string bytes):\n", .{
        zir.instructions.len,
        zir.extra.len,
        zir.string_bytes.len,
    });

    // ? Error-ZIR has no instructions, so guard on the instruction list -- the error flag alone
    // can be suppressed, letting a walk-then-panic through.
    if (zir.instructions.len == 0) return;

    var sink: TextSink = .{ .zir = zir, .stdout = stdout };
    for (zir.typeDecls(.main_struct_inst)) |decl_inst| {
        const node = zir.instructions.items(.data)[@backingInt(decl_inst)].declaration.src_node;
        if (tree.nodeToSpan(node).start < input_start) continue;
        try ZirWalk.walkDecl(TextSink, zir, decl_inst, &sink);
    }
}

const idx_col_width: u32 = 7;
const summary_col: u32 = 40;
const indent_step: u32 = 4;

/// `ZirWalk` sink that renders the indented `%N tag  <summary>` listing,
/// with `decl`/section headers above the bodies they introduce.
const TextSink = struct {
    zir: Zir,
    stdout: *std.Io.Writer,
    indent: u32 = 0,

    pub fn openDeclaration(self: *TextSink, decl_inst: Zir.Inst.Index, base: Ast.Node.Index) !void {
        _ = base;
        try self.stdout.splatByteAll(' ', idx_col_width + self.indent);
        const u = self.zir.getDeclaration(decl_inst);
        const name = if (u.name == .empty)
            "<unnamed>"
        else
            self.zir.nullTerminatedString(u.name);
        try self.stdout.print(
            "decl %{d} {s}  kind={s}  linkage={s}  pub={}\n",
            .{ @backingInt(decl_inst), name, @tagName(u.kind), @tagName(u.linkage), u.is_pub },
        );
        self.indent += indent_step;
    }

    pub fn closeDeclaration(self: *TextSink) !void {
        self.indent -= indent_step;
    }

    pub fn openSection(self: *TextSink, label: []const u8) !void {
        try self.stdout.splatByteAll(' ', idx_col_width + self.indent);
        try self.stdout.print("{s}:\n", .{label});
        self.indent += indent_step;
    }

    pub fn closeSection(self: *TextSink) !void {
        self.indent -= indent_step;
    }

    pub fn openInstruction(
        self: *TextSink,
        inst: Zir.Inst.Index,
        tag: Zir.Inst.Tag,
        data: Zir.Inst.Data,
        base: Ast.Node.Index,
    ) !void {
        _ = base;
        const idx: u32 = @backingInt(inst);
        var idx_buf: [16]u8 = undefined;
        const idx_str = std.fmt.bufPrint(&idx_buf, "%{d}", .{idx}) catch unreachable;
        try self.stdout.writeAll(idx_str);
        try self.stdout.splatByteAll(' ', idx_col_width - @as(u32, @intCast(idx_str.len)));
        try self.stdout.splatByteAll(' ', self.indent);
        const tag_name = @tagName(tag);
        try self.stdout.writeAll(tag_name);
        const written: u32 = idx_col_width + self.indent + @as(u32, @intCast(tag_name.len));
        if (written < summary_col) {
            try self.stdout.splatByteAll(' ', summary_col - written);
        } else {
            try self.stdout.writeByte(' ');
        }
        try ZirSummary.write(self.zir, tag, data, self.stdout);
        try self.stdout.writeAll("\n");
    }

    pub fn closeInstruction(self: *TextSink) !void {
        _ = self;
    }
};

test "the listing shows the input's own declaration and resolves the session's names" {
    const build_options = @import("build_options");
    const testing = std.testing;

    const session = try Session.init(
        std.heap.smp_allocator,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();

    var diag_buf: [4096]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    try session.declare("const x: u32 = 40;", &diag);

    var out: std.Io.Writer.Allocating = .init(testing.allocator);
    defer out.deinit();
    try dumpInput(session, "x + 2", &out.writer);

    // ? The walker drives the sink as declaration -> section -> instruction, so the input's
    // wrapper declaration precedes the addition lowered beneath it, and the session's own
    // declarations stay out of the listing.
    const text = out.written();
    const decl_at = std.mem.indexOf(u8, text, InputShape.expression_decl_name) orelse
        return error.MissingDeclaration;
    const add_at = std.mem.indexOf(u8, text, "add") orelse return error.MissingAdd;
    try testing.expect(add_at > decl_at);
    try testing.expect(std.mem.indexOf(u8, text, "__line") == null);
    try testing.expect(std.mem.indexOf(u8, text, "error:") == null);
}
