//! `:dump <expr>` -- the compiler's parse and lowering of the input: its wrapped source, its AST
//! declarations and its ZIR listing. The input is lowered after the session's declarations, where
//! the session evaluates it, so the names it uses resolve; the listing shows the input alone.

const std = @import("std");
const assert = std.debug.assert;

const compiler = @import("compiler");
const repl = @import("repl");
const Session = repl.Session;
const Command = @import("Command.zig").Command;
const InputShape = repl.front.InputShape;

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
                if (trimmed.len > InputShape.input_bytes_max) {
                    return InputShape.writeInputTooLong(stdout, trimmed.len);
                }
                if (try InputShape.exceedsNestingDepth(session.gpa, trimmed)) {
                    return stdout.print("input {s}\n", .{InputShape.nesting_depth_exceeded});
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

/// Dumps one input unit as the session would write it into its source after its lines (see
/// `Session.evalExpr`); the caller splits off a trailing expression.
fn dumpInput(session: *Session, input: []const u8, stdout: *std.Io.Writer) !void {
    const gpa = session.gpa;
    const injection = session.source.items;
    const name = try session.lineName();
    defer gpa.free(name);
    const line: [:0]u8 = switch (try InputShape.shape(gpa, input)) {
        .expression => (try InputShape.ExpressionSource.init(gpa, name, input)).text,
        .declaration => try gpa.dupeSentinel(u8, input, 0),
    };
    defer gpa.free(line);
    const text = try std.mem.concatWithSentinel(gpa, u8, &.{ injection, line }, 0);
    defer gpa.free(text);

    var tree = try Ast.parse(gpa, text, .{ .mode = .zig });
    defer tree.deinit(gpa);
    var zir = try std.zig.AstGen.generate(gpa, tree);
    defer zir.deinit(gpa);

    // ? The session's declarations come first in the lowered source; a node that starts at or
    // after their end belongs to the input.
    const input_start: u32 = @intCast(injection.len);
    try dumpSource(text[input_start..], stdout);
    if (zir.hasCompileErrors()) return dumpErrors(gpa, zir, tree, stdout);
    try dumpAst(tree, input_start, stdout);
    try dumpZir(gpa, zir, tree, input_start, stdout);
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

fn dumpZir(
    gpa: std.mem.Allocator,
    zir: Zir,
    tree: Ast,
    input_start: u32,
    stdout: *std.Io.Writer,
) !void {
    try stdout.print("\nzir ({d} instructions, {d} extra words, {d} string bytes):\n", .{
        zir.instructions.len,
        zir.extra.len,
        zir.string_bytes.len,
    });

    // ? ZIR with errors stops before this (see `dump`), so lowering succeeded.
    assert(!zir.loweringFailed());

    // ? Each of the input's declarations in the format of `zig ast-check -t`.
    for (zir.typeDecls(.main_struct_inst)) |decl_inst| {
        const node = zir.instructions.items(.data)[@backingInt(decl_inst)].declaration.src_node;
        if (tree.nodeToSpan(node).start < input_start) continue;
        try compiler.print_zir.renderDeclaration(gpa, tree, zir, decl_inst, stdout);
    }
}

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
    try session.declare("const x: u32 = 98765;", &diag);

    var out: std.Io.Writer.Allocating = .init(testing.allocator);
    defer out.deinit();
    try dumpInput(session, "x + 2", &out.writer);

    // ? The walker drives the sink as declaration -> section -> instruction, so the input's
    // function precedes the addition lowered beneath it, and the session's own declarations, the
    // only source of `98765`, stay out of the listing.
    const name = try session.lineName();
    defer session.gpa.free(name);
    const text = out.written();
    const decl_at = std.mem.indexOf(u8, text, name) orelse return error.MissingDeclaration;
    const add_at = std.mem.indexOf(u8, text, "add") orelse return error.MissingAdd;
    try testing.expect(add_at > decl_at);
    try testing.expect(std.mem.indexOf(u8, text, "98765") == null);
    try testing.expect(std.mem.indexOf(u8, text, "error:") == null);
}
