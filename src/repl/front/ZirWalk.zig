//! A traversal of every body in a ZIR file, reporting nesting to a sink so a textual dump and a
//! structured view share one notion of the tree. It visits the bodies the compiler's ZIR printer
//! does (see `print_zir.Writer.writeInstToStream`), in the same order.
//!
//! `base` (passed to the sink) is the node a ZIR `src_node` or `src_tok` is relative to: the
//! enclosing declaration's node, a container's node for its members, or the baseline node a
//! container records for its field and argument bodies (see `print_zir.Writer.parent_decl_node`).

const std = @import("std");
const Ast = std.zig.Ast;
const Zir = std.zig.Zir;

pub fn Walker(comptime Sink: type) type {
    return struct {
        zir: Zir,
        sink: *Sink,

        const Self = @This();

        /// Walks the file's root container, which holds every other instruction.
        pub fn run(self: *Self) anyerror!void {
            if (self.zir.instructions.len == 0) return;
            try self.instruction(.main_struct_inst, .root);
        }

        fn declaration(self: *Self, decl_inst: Zir.Inst.Index) anyerror!void {
            const decl = self.zir.getDeclaration(decl_inst);
            const base = decl.src_node;
            try self.sink.openDeclaration(decl_inst, base);
            if (decl.type_body) |b| try self.section("type_body", b, base);
            if (decl.align_body) |b| try self.section("align_body", b, base);
            if (decl.linksection_body) |b| try self.section("linksection_body", b, base);
            if (decl.addrspace_body) |b| try self.section("addrspace_body", b, base);
            if (decl.value_body) |b| try self.section("value_body", b, base);
            try self.sink.closeDeclaration();
        }

        fn section(
            self: *Self,
            label: []const u8,
            slice: []const Zir.Inst.Index,
            base: Ast.Node.Index,
        ) anyerror!void {
            if (slice.len == 0) return;
            try self.sink.openSection(label);
            for (slice) |inst| try self.instruction(inst, base);
            try self.sink.closeSection();
        }

        fn instruction(self: *Self, inst: Zir.Inst.Index, base: Ast.Node.Index) anyerror!void {
            const index = @backingInt(inst);
            const tag = self.zir.instructions.items(.tag)[index];
            const data = self.zir.instructions.items(.data)[index];
            if (tag == .declaration) return self.declaration(inst);
            try self.sink.openInstruction(inst, tag, data, base);
            try self.bodies(inst, tag, data, base);
            try self.sink.closeInstruction();
        }

        fn bodies(
            self: *Self,
            inst: Zir.Inst.Index,
            tag: Zir.Inst.Tag,
            data: Zir.Inst.Data,
            base: Ast.Node.Index,
        ) anyerror!void {
            const zir = self.zir;
            switch (tag) {
                // ? See `writeBlock`.
                .block,
                .block_inline,
                .suspend_block,
                .loop,
                .typeof_builtin,
                .validate_ptr_struct_init,
                .validate_ptr_array_init,
                => {
                    const e = zir.extraData(Zir.Inst.Block, data.pl_node.payload_index);
                    try self.section("body", zir.bodySlice(e.end, e.data.body_len), base);
                },
                .block_comptime => {
                    const e = zir.extraData(Zir.Inst.BlockComptime, data.pl_node.payload_index);
                    try self.section("body", zir.bodySlice(e.end, e.data.body_len), base);
                },
                .condbr, .condbr_inline => {
                    const e = zir.extraData(Zir.Inst.CondBr, data.pl_node.payload_index);
                    const then_body = zir.bodySlice(e.end, e.data.then_body_len);
                    const else_body = zir.bodySlice(e.end + then_body.len, e.data.else_body_len);
                    try self.section("then", then_body, base);
                    try self.section("else", else_body, base);
                },
                .@"try", .try_ptr => {
                    const e = zir.extraData(Zir.Inst.Try, data.pl_node.payload_index);
                    try self.section("body", zir.bodySlice(e.end, e.data.body_len), base);
                },
                .bool_br_and, .bool_br_or => {
                    const e = zir.extraData(Zir.Inst.BoolBr, data.pl_node.payload_index);
                    try self.section("rhs", zir.bodySlice(e.end, e.data.body_len), base);
                },
                .@"defer" => {
                    const body = zir.bodySlice(data.@"defer".index, data.@"defer".len);
                    try self.section("body", body, base);
                },
                .param, .param_comptime => {
                    const e = zir.extraData(Zir.Inst.Param, data.pl_tok.payload_index);
                    try self.section("type", zir.bodySlice(e.end, e.data.type.body_len), base);
                },
                .call => try self.callArgs(Zir.Inst.Call, data, base),
                .field_call => try self.callArgs(Zir.Inst.FieldCall, data, base),
                .switch_block, .switch_block_ref, .switch_block_err_union => {
                    try self.switchBodies(inst, base);
                },
                .func, .func_inferred => {
                    const info = zir.getFnInfo(inst);
                    try self.section("ret_ty_body", info.ret_ty_body, base);
                    try self.section("body", info.body, base);
                },
                .func_fancy => {
                    // ? See `writeFuncFancy`; `Zir.FnInfo` leaves the calling convention out.
                    const e = zir.extraData(Zir.Inst.FuncFancy, data.pl_node.payload_index);
                    if (e.data.bits.has_cc_body) {
                        const body_len = zir.extra[e.end];
                        try self.section("cc_body", zir.bodySlice(e.end + 1, body_len), base);
                    }
                    const info = zir.getFnInfo(inst);
                    try self.section("ret_ty_body", info.ret_ty_body, base);
                    try self.section("body", info.body, base);
                },
                .extended => try self.extendedBodies(inst, data.extended, base),
                else => {},
            }
        }

        /// See `writeCall`: each argument is a body, ending where the next starts.
        fn callArgs(
            self: *Self,
            comptime Extra: type,
            data: Zir.Inst.Data,
            base: Ast.Node.Index,
        ) anyerror!void {
            const zir = self.zir;
            const e = zir.extraData(Extra, data.pl_node.payload_index);
            const args_len = e.data.flags.args_len;
            const body = zir.extra[e.end..];
            var arg_start: u32 = args_len;
            for (0..args_len) |arg_index| {
                const arg_end = zir.extra[e.end + arg_index];
                try self.section("arg", @ptrCast(body[arg_start..arg_end]), base);
                arg_start = arg_end;
            }
        }

        /// See `writeSwitchBlock`.
        fn switchBodies(self: *Self, inst: Zir.Inst.Index, base: Ast.Node.Index) anyerror!void {
            const zir = self.zir;
            const zir_switch = zir.getSwitchBlock(inst);
            var extra_index = zir_switch.end;
            if (zir_switch.non_err_case) |case| try self.section("non_err", case.body, base);
            if (zir_switch.else_case) |case| try self.section("else", case.body, base);

            var cases = zir_switch.iterateCases();
            while (cases.next()) |case| {
                const prong_body = zir.bodySlice(extra_index, case.prong_info.body_len);
                extra_index += prong_body.len;
                for (case.item_infos) |item_info| switch (item_info.unwrap()) {
                    .enum_literal, .error_value, .under => {},
                    .body_len => |body_len| {
                        try self.section("item", zir.bodySlice(extra_index, body_len), base);
                        extra_index += body_len;
                    },
                };
                for (case.range_infos) |range_info| {
                    for (range_info) |bound| switch (bound.unwrap()) {
                        .enum_literal, .error_value => {},
                        .under => unreachable, // ? `_..._` doesn't parse.
                        .body_len => |body_len| {
                            try self.section("range", zir.bodySlice(extra_index, body_len), base);
                            extra_index += body_len;
                        },
                    };
                }
                try self.section("prong", prong_body, base);
            }
        }

        /// See `writeStructDecl`, `writeUnionDecl`, `writeEnumDecl`, `writeOpaqueDecl` and
        /// `writeTypeofPeer`.
        fn extendedBodies(
            self: *Self,
            inst: Zir.Inst.Index,
            extended: Zir.Inst.Extended.InstData,
            base: Ast.Node.Index,
        ) anyerror!void {
            const zir = self.zir;
            switch (extended.opcode) {
                .struct_decl => {
                    const decl = zir.getStructDecl(inst);
                    if (decl.backing_int_type_body) |body| {
                        try self.section("backing_int", body, decl.arg_baseline_src_node);
                    }
                    try self.declarations(decl.decls);
                    const field_base = decl.fields_baseline_src_node;
                    var fields = decl.iterateFields();
                    while (fields.next()) |field| {
                        try self.section("field_type", field.type_body, field_base);
                        if (field.align_body) |body| {
                            try self.section("field_align", body, field_base);
                        }
                        if (field.default_body) |body| {
                            try self.section("field_default", body, field_base);
                        }
                    }
                },
                .union_decl => {
                    const decl = zir.getUnionDecl(inst);
                    if (decl.arg_type_body) |body| {
                        try self.section("arg_type", body, decl.arg_baseline_src_node);
                    }
                    try self.declarations(decl.decls);
                    const field_base = decl.fields_baseline_src_node;
                    var fields = decl.iterateFields();
                    while (fields.next()) |field| {
                        if (field.type_body) |body| {
                            try self.section("field_type", body, field_base);
                        }
                        if (field.align_body) |body| {
                            try self.section("field_align", body, field_base);
                        }
                        if (field.value_body) |body| {
                            try self.section("field_value", body, field_base);
                        }
                    }
                },
                .enum_decl => {
                    const decl = zir.getEnumDecl(inst);
                    if (decl.tag_type_body) |body| {
                        try self.section("tag_type", body, decl.arg_baseline_src_node);
                    }
                    try self.declarations(decl.decls);
                    var fields = decl.iterateFields();
                    while (fields.next()) |field| {
                        if (field.value_body) |body| {
                            try self.section("field_value", body, decl.fields_baseline_src_node);
                        }
                    }
                },
                .opaque_decl => try self.declarations(zir.getOpaqueDecl(inst).decls),
                .typeof_peer => {
                    const e = zir.extraData(Zir.Inst.TypeOfPeer, extended.operand);
                    const body = zir.bodySlice(e.data.body_index, e.data.body_len);
                    try self.section("body", body, base);
                },
                else => {},
            }
        }

        fn declarations(self: *Self, decls: []const Zir.Inst.Index) anyerror!void {
            for (decls) |decl_inst| try self.declaration(decl_inst);
        }
    };
}

/// Walks every instruction in `zir`, reporting its structure to `sink`.
pub fn walk(comptime Sink: type, zir: Zir, sink: *Sink) anyerror!void {
    var w = Walker(Sink){ .zir = zir, .sink = sink };
    try w.run();
}

/// Walks a single declaration, for callers wanting only one of several (e.g. dropping an injected
/// prelude).
pub fn walkDecl(
    comptime Sink: type,
    zir: Zir,
    decl_inst: Zir.Inst.Index,
    sink: *Sink,
) anyerror!void {
    var w = Walker(Sink){ .zir = zir, .sink = sink };
    try w.declaration(decl_inst);
}
