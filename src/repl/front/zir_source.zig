//! The source span a ZIR instruction came from, read from the data its tag carries (see
//! `Zir.Inst.Tag.data_tags`): a node or token offset from its declaration, the line and column of
//! a `dbg_stmt`, or, for an extended instruction, the node its opcode documents (see
//! `Zir.Inst.Extended`). An instruction whose data doesn't hold a position, such as an integer
//! literal or a type declaration, returns null.

const std = @import("std");
const Ast = std.zig.Ast;
const Zir = std.zig.Zir;

/// The span of `inst`, whose offsets are relative to the declaration node `base` of `tree`.
pub fn span(zir: Zir, tree: *const Ast, base: Ast.Node.Index, inst: Zir.Inst.Index) ?Ast.Span {
    const tag = zir.instructions.items(.tag)[@backingInt(inst)];
    const data = zir.instructions.items(.data)[@backingInt(inst)];
    return switch (Zir.Inst.Tag.data_tags[@backingInt(tag)]) {
        .un_node => nodeSpan(tree, base, data.un_node.src_node),
        .un_tok => tokenSpan(tree, base, data.un_tok.src_tok),
        .pl_node => nodeSpan(tree, base, data.pl_node.src_node),
        .pl_tok => tokenSpan(tree, base, data.pl_tok.src_tok),
        .str_tok => tokenSpan(tree, base, data.str_tok.src_tok),
        .tok => tokenSpan(tree, base, data.tok),
        .node => nodeSpan(tree, base, data.node),
        .int_type => nodeSpan(tree, base, data.int_type.src_node),
        .@"unreachable" => nodeSpan(tree, base, data.@"unreachable".src_node),
        .inst_node => nodeSpan(tree, base, data.inst_node.src_node),
        .@"break" => {
            const payload = zir.extraData(Zir.Inst.Break, data.@"break".payload_index).data;
            const operand = payload.operand_src_node.unwrap() orelse return null;
            return nodeSpan(tree, base, operand);
        },
        .dbg_stmt => lineColumnSpan(tree, base, data.dbg_stmt),
        .extended => extendedSpan(zir, tree, base, data.extended),
        .bin,
        .str,
        .int,
        .float,
        .ptr_type,
        .str_op,
        .@"defer",
        .save_err_ret_index,
        .elem_val_imm,
        .declaration,
        => null,
    };
}

fn extendedSpan(
    zir: Zir,
    tree: *const Ast,
    base: Ast.Node.Index,
    extended: Zir.Inst.Extended.InstData,
) ?Ast.Span {
    const operand_node: Ast.Node.Offset = @fromBackingInt(@as(i32, @bitCast(extended.operand)));
    const Inst = Zir.Inst;
    return switch (extended.opcode) {
        .this,
        .ret_addr,
        .error_return_trace,
        .frame,
        .frame_address,
        .breakpoint,
        .disable_instrumentation,
        .disable_intrinsics,
        .c_va_start,
        .in_comptime,
        .closure_get,
        .std_lang_value,
        .validate_c_type,
        => nodeSpan(tree, base, operand_node),

        .round_op_ty,
        .wasm_memory_size,
        .set_float_mode,
        .int_from_error,
        .error_from_int,
        .reify_slice_arg_ty,
        .reify_pointer_sentinel_ty,
        .reify_tuple,
        .c_va_copy,
        .c_va_end,
        .ptr_cast_no_dest,
        .work_item_id,
        .work_group_size,
        .work_group_id,
        .branch_hint,
        .float_op_result_ty,
        => nodeSpan(tree, base, zir.extraData(Inst.UnNode, extended.operand).data.node),

        .builtin_extern,
        .add_with_overflow,
        .sub_with_overflow,
        .mul_with_overflow,
        .shl_with_overflow,
        .round_op,
        .wasm_memory_grow,
        .prefetch,
        .error_cast,
        .reify_enum_value_slice_ty,
        .c_va_arg,
        .ptr_cast_full,
        => nodeSpan(tree, base, zir.extraData(Inst.BinNode, extended.operand).data.node),

        .compile_log,
        .min_multi,
        .max_multi,
        => nodeSpan(tree, base, zir.extraData(Inst.NodeMultiOp, extended.operand).data.src_node),

        .typeof_peer => nodeSpan(
            tree,
            base,
            zir.extraData(Inst.TypeOfPeer, extended.operand).data.src_node,
        ),
        .alloc => nodeSpan(
            tree,
            base,
            zir.extraData(Inst.AllocExtended, extended.operand).data.src_node,
        ),
        .@"asm", .asm_expr => nodeSpan(
            tree,
            base,
            zir.extraData(Inst.Asm, extended.operand).data.src_node,
        ),
        .select => nodeSpan(tree, base, zir.extraData(Inst.Select, extended.operand).data.node),
        .cmpxchg => nodeSpan(tree, base, zir.extraData(Inst.Cmpxchg, extended.operand).data.node),
        .restore_err_ret_index => nodeSpan(
            tree,
            base,
            zir.extraData(Inst.RestoreErrRetIndex, extended.operand).data.src_node,
        ),
        .field_parent_ptr => nodeSpan(
            tree,
            base,
            zir.extraData(Inst.FieldParentPtr, extended.operand).data.src_node,
        ),
        .reify_pointer => nodeSpan(
            tree,
            base,
            zir.extraData(Inst.ReifyPointer, extended.operand).data.node,
        ),
        .reify_fn, .reify_spirv_type => nodeSpan(
            tree,
            base,
            zir.extraData(Inst.ReifyFn, extended.operand).data.node,
        ),

        // ? Type declarations and `@src` record only a line, and the rest don't hold a position.
        .struct_decl,
        .enum_decl,
        .union_decl,
        .opaque_decl,
        .tuple_decl,
        .builtin_src,
        .reify_struct,
        .reify_union,
        .reify_enum,
        .value_placeholder,
        .inplace_arith_result_ty,
        .dbg_empty_stmt,
        .astgen_error,
        => null,
    };
}

fn nodeSpan(tree: *const Ast, base: Ast.Node.Index, offset: Ast.Node.Offset) Ast.Span {
    return nodeExtent(tree, offset.toAbsolute(base));
}

/// The bytes from `node`'s first token to the end of its last. `Ast.nodeToSpan` narrows a node
/// that spans lines to one of them, for an error message's caret.
pub fn nodeExtent(tree: *const Ast, node: Ast.Node.Index) Ast.Span {
    const first = tree.firstToken(node);
    const last = tree.lastToken(node);
    const end: u32 = @intCast(tree.tokenStart(last) + tree.tokenSlice(last).len);
    const main = tree.tokenStart(tree.nodeMainToken(node));
    return .{ .start = tree.tokenStart(first), .end = end, .main = main };
}

fn tokenSpan(tree: *const Ast, base: Ast.Node.Index, offset: Ast.TokenOffset) Ast.Span {
    return tokenIndexSpan(tree, offset.toAbsolute(tree.firstToken(base)));
}

fn tokenIndexSpan(tree: *const Ast, token: Ast.TokenIndex) Ast.Span {
    const start = tree.tokenStart(token);
    const end: u32 = @intCast(start + tree.tokenSlice(token).len);
    return .{ .start = start, .end = end, .main = start };
}

/// The token a `dbg_stmt` points at. Its line counts from the line of the declaration's first
/// token and its column from the start of that line, both from zero (see `Zir.Inst.LineColumn`).
fn lineColumnSpan(tree: *const Ast, base: Ast.Node.Index, position: Zir.Inst.LineColumn) ?Ast.Span {
    const source = tree.source;
    var line_start: usize = tree.tokenStart(tree.firstToken(base));
    while (line_start > 0 and source[line_start - 1] != '\n') line_start -= 1;
    var lines: u32 = 0;
    while (lines < position.line) : (lines += 1) {
        const newline = std.mem.indexOfScalarPos(u8, source, line_start, '\n') orelse return null;
        line_start = newline + 1;
    }
    const offset = line_start + position.column;
    if (offset >= source.len) return null;

    const starts = tree.tokens.items(.start);
    var low: usize = 0;
    var high: usize = starts.len;
    while (low < high) {
        const middle = low + (high - low) / 2;
        if (starts[middle] <= offset) low = middle + 1 else high = middle;
    }
    if (low == 0) return null;
    const token: Ast.TokenIndex = @intCast(low - 1);
    const token_span = tokenIndexSpan(tree, token);
    if (offset >= token_span.end) return null;
    return token_span;
}
