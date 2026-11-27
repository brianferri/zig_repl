//! A tree-walking interpreter over the real compiler's `Air`. The frontend analyzes a runtime body
//! to `Air` and `air_capture_hook` hands it here; `run` walks the main block, recursing into Zig
//! callees through the captured-body map and servicing `extern` intrinsics at the leaf through the
//! shared handler. Running on the runtime plane gives side effects -- the output std print emits.
//!
//! Every value is bytes, laid out as the target lays it out (see `layout`), and memory is the
//! interpreter's own (see `Memory`): pointers carry the allocation they point into, and every
//! access is checked against that allocation. Arithmetic, comparison and conversion read their
//! operands back as compiler values and compute through the compiler's own folds.

const std = @import("std");
const compiler = @import("compiler");
const intrinsics = @import("intrinsics.zig");
const lowering = @import("lowering.zig");
const layout = @import("interp/layout.zig");
const Memory = @import("interp/Memory.zig");

const arith = compiler.arith;
const Air = compiler.Air;
const Value = compiler.Value;
const Type = compiler.Type;
const Index = compiler.InternPool.Index;
const PerThread = compiler.Zcu.PerThread;
const Bytes = Memory.Bytes;
const Pointer = Memory.Pointer;

/// The interpreter the capture hook feeds. A session points this at its own instance before analysis.
pub var active: ?*Interpreter = null;

/// Named so the mutually recursive walk (`runFunc` -> `execCall` -> `runFunc`) has a fixed set
/// instead of an inferred one, which cannot close a cycle.
pub const Error = compiler.Zcu.CompileError || error{
    AnalysisFail,
    BodyNotCaptured,
    UnhandledExtern,
    CalleeNotCallable,
    UnsupportedAirTag,
    MalformedAir,
    /// A result reaches a local whose final value points back into itself, which an anon decl
    /// cannot hold (see `Sema.zirMakePtrConst`).
    SelfReferentialLocal,
    /// An instruction ran on operands outside its contract, such as a zero divisor, a shift amount
    /// as wide as its operand, an access outside an allocation or through a freed one, or
    /// `unreachable` reached. Runtime safety checks most of these with separate instructions, so
    /// this happens where safety is off, and the language defines no result.
    IllegalBehavior,
    /// The program ran `trap`, as `@trap()` and a panic handler's abort do.
    Trap,
};

/// How a body exited: a value to the function's caller, a branch to an enclosing block carrying
/// that block's result, a jump back to the start of an enclosing loop, or a dispatch back to an
/// enclosing `loop_switch_br` carrying its next operand.
const Flow = union(enum) {
    @"return": Bytes,
    br: struct { block: Air.Inst.Index, value: Bytes },
    repeat: Air.Inst.Index,
    dispatch: struct { block: Air.Inst.Index, value: Bytes },
};

/// Installs the body-capture hook. The hook is process-global, so it is set once.
pub fn register() void {
    compiler.Zcu.PerThread.air_capture_hook = &capture;
}

/// Takes a body the session's compilation analyzes. That compilation doesn't emit a binary, so the
/// interpreter is the body's only consumer. Any other compilation in the process (a codegen compile)
/// emits a binary, and its backend takes the body the hook leaves, on its own codegen task (see
/// `Zcu.Feature.separate_thread`); the explorer's lowering reads it first (see `lowering`).
fn capture(
    pt: PerThread,
    func: Index,
    air: Air,
    air_origins: []const compiler.Sema.AirOrigin,
) error{OutOfMemory}!void {
    const session_zcu: ?*compiler.Zcu = if (active) |interpreter| interpreter.zcu else null;
    if (session_zcu != pt.zcu) {
        std.debug.assert(pt.zcu.comp.bin_file != null); // ? its backend takes the body
        return lowering.capture(pt, func, air, air_origins);
    }
    const self = active.?;
    const ip = &pt.zcu.intern_pool;
    var liveness = Air.Liveness.analyze(pt.zcu, air, ip) catch |err| {
        var owned = air;
        owned.deinit(pt.zcu.gpa);
        return err;
    };
    errdefer liveness.deinit(self.gpa);
    const gop = try self.bodies.getOrPut(self.gpa, func);
    if (gop.found_existing) gop.value_ptr.deinit(self.gpa);
    gop.value_ptr.* = .{ .air = air, .liveness = liveness };
}

/// A captured runtime body with the liveness the backends lower it by (see `Zcu.PerThread.runCodegen`).
const Body = struct {
    air: Air,
    liveness: Air.Liveness,

    fn deinit(body: *Body, gpa: std.mem.Allocator) void {
        body.liveness.deinit(gpa);
        body.air.deinit(gpa);
    }
};

pub const Interpreter = struct {
    gpa: std.mem.Allocator,
    /// Holds the values a run computes, released when the next run starts.
    arena: std.heap.ArenaAllocator,
    bodies: std.AutoHashMapUnmanaged(Index, Body),
    /// The compilation whose bodies the interpreter runs, set by the session before its first analysis.
    zcu: ?*compiler.Zcu = null,
    /// The session's memory: globals and constants last for the session, and a function's locals
    /// until it returns.
    memory: Memory,
    /// The running line's state, set while `run` is on the stack.
    line: ?*Line = null,

    /// What a running line keeps across its calls.
    const Line = struct {
        /// A holder `Sema` and `Block` for the compiler's comptime primitives (see `arith`), which
        /// take them for their allocator and per-thread handle.
        sema: compiler.Sema,
        block: compiler.Sema.Block,
        /// The error return trace the running function records into. A function that starts a
        /// trace sets it (`set_err_return_trace`), and a callee inherits its caller's, as a backend
        /// passes it in a hidden argument (see `Sema.setupErrorReturnTrace`).
        err_return_trace: ?Pointer = null,
        /// How many calls are running. The first function's locals outlive its return, until its
        /// result is read back (see `run`).
        depth: u32 = 0,
        /// The locals freed when the line ends: the first function's and its error return trace's.
        line_locals: std.ArrayList(Memory.Allocation.Id) = .empty,
    };

    /// One running call.
    const Call = struct {
        frame: []Bytes,
        args: []const Bytes,
        /// The locals the call's `alloc`s made, freed when it returns.
        locals: std.ArrayList(Memory.Allocation.Id) = .empty,
    };

    pub fn init(gpa: std.mem.Allocator) Interpreter {
        return .{ .gpa = gpa, .arena = .init(gpa), .bodies = .empty, .memory = .init(gpa) };
    }

    pub fn deinit(self: *Interpreter) void {
        var it = self.bodies.valueIterator();
        while (it.next()) |body| body.deinit(self.gpa);
        self.bodies.deinit(self.gpa);
        self.memory.deinit();
        self.arena.deinit();
    }

    /// Forgets what earlier runs left behind: every global's value and every allocation. The
    /// captured bodies stay: the compiler analyzes an unchanged function once and captures its body
    /// only then, so a function declared again after a reset runs on the body captured before it.
    pub fn reset(self: *Interpreter) void {
        self.memory.reset();
    }

    fn context(self: *Interpreter, pt: PerThread) layout.Context {
        return .{ .pt = pt, .memory = &self.memory, .arena = self.arena.allocator() };
    }

    /// Interprets the captured body of `func`, the top of a call tree, and reads its result back as
    /// a compiler value (see `layout.read`). Values the run computes live in the arena, released
    /// when the next run starts. A run that fails puts back every global it wrote.
    pub fn run(self: *Interpreter, pt: PerThread, func: Index, args: []const Value) Error!Value {
        _ = self.arena.reset(.retain_capacity);

        const zcu = pt.zcu;
        const ip = &zcu.intern_pool;
        const func_info = zcu.funcInfo(func);
        const owner_nav = ip.getNav(func_info.owner_nav);
        const decl_analysis = owner_nav.analysis.?;
        const zir = zcu.fileByIndex(decl_analysis.zir_index.resolveFile(ip)).zir.?;
        const fn_ty_info = zcu.typeToFunc(Type.fromInterned(func_info.ty)).?;

        var sema_arena = std.heap.ArenaAllocator.init(self.gpa);
        defer sema_arena.deinit();
        var comptime_err_ret_trace: std.ArrayList(compiler.Zcu.LazySrcLoc) = .empty;
        defer comptime_err_ret_trace.deinit(self.gpa);

        var line: Line = .{
            .sema = .{
                .pt = pt,
                .gpa = self.gpa,
                .arena = sema_arena.allocator(),
                .code = zir,
                .owner = compiler.InternPool.AnalUnit.wrap(.{ .func = func }),
                .func_index = func,
                .func_is_naked = fn_ty_info.cc == .naked,
                .fn_ret_ty = Type.fromInterned(fn_ty_info.return_type),
                .fn_ret_ty_ies = null,
                .comptime_err_ret_trace = &comptime_err_ret_trace,
            },
            .block = undefined,
        };
        line.block = .{
            .parent = null,
            .sema = &line.sema,
            .namespace = decl_analysis.namespace,
            .instructions = .empty,
            .inlining = null,
            .comptime_reason = null,
            .src_baseline = .{ .inst = decl_analysis.zir_index, .node = .main },
            .type_name_ctx = owner_nav.name,
            .type_fqn_ctx = owner_nav.fqn,
        };
        defer line.sema.deinit();
        defer line.block.instructions.deinit(self.gpa);
        self.line = &line;
        defer self.line = null;

        var succeeded = false;
        self.memory.startRun();
        defer self.memory.endRun(succeeded);
        defer for (line.line_locals.items) |id| self.memory.free(id);

        if (zcu.comp.config.any_error_tracing and ip.funcAnalysisUnordered(func).has_error_trace) {
            line.err_return_trace = try self.startErrorReturnTrace(pt);
        }
        const arg_bytes = try self.arena.allocator().alloc(Bytes, args.len);
        for (args, arg_bytes) |arg, *bytes| bytes.* = try layout.encode(self.context(pt), arg);
        const result = try self.runFunc(pt, func, arg_bytes);

        var promoted: layout.Promoted = .empty;
        const value = try layout.read(self.context(pt), &promoted, .fromInterned(fn_ty_info.return_type), result, 0);
        succeeded = true;
        return value;
    }

    /// The error return trace a run's first function records into. That function has the default
    /// calling convention, so it receives its trace from its caller, the interpreter; the trace is
    /// built as `Sema.setupErrorReturnTrace` builds one for a function that starts its own: room for
    /// 32 return addresses and an index of 0. Returns null when the analysis never resolved
    /// `std.lang.StackTrace`, since no code then reads a trace.
    fn startErrorReturnTrace(self: *Interpreter, pt: PerThread) Error!?Pointer {
        const zcu = pt.zcu;
        const ip = &zcu.intern_pool;
        const stack_trace_index = zcu.std_lang_decl_values.get(.StackTrace);
        if (stack_trace_index == .none) return null;
        const stack_trace_ty: Type = .fromInterned(stack_trace_index);
        const line = self.line.?;

        const address_count = 32;
        const addresses_ty = try pt.arrayType(.{ .len = address_count, .child = .usize_type });
        const addresses = try self.memory.allocate(.{ .local = addresses_ty }, addresses_ty.abiSize(zcu), addresses_ty.abiAlignment(zcu));
        try line.line_locals.append(self.arena.allocator(), addresses);
        const trace = try self.memory.allocate(.{ .local = stack_trace_ty }, stack_trace_ty.abiSize(zcu), stack_trace_ty.abiAlignment(zcu));
        try line.line_locals.append(self.arena.allocator(), trace);

        const struct_type = ip.loadStructType(stack_trace_index);
        const index_name = try ip.getOrPutString(zcu.gpa, zcu.comp.io, pt.tid, "index", .no_embedded_nulls);
        const addresses_name = try ip.getOrPutString(zcu.gpa, zcu.comp.io, pt.tid, "instruction_addresses", .no_embedded_nulls);
        const index_field = struct_type.nameIndex(ip, index_name) orelse return error.MalformedAir;
        const addresses_field = struct_type.nameIndex(ip, addresses_name) orelse return error.MalformedAir;

        const trace_pointer: Pointer = .{ .allocation = trace, .address = self.memory.get(trace).address };
        const addresses_pointer: Pointer = .{ .allocation = addresses, .address = self.memory.get(addresses).address };
        const usize_ty: Type = .fromInterned(.usize_type);
        var slice = try self.zeroBytes(2 * layout.pointerSize(zcu));
        try layout.writePointer(self.context(pt), self.arena.allocator(), &slice, 0, addresses_pointer);
        try layout.write(self.context(pt), self.arena.allocator(), &slice, layout.pointerSize(zcu), try pt.intValue(usize_ty, address_count));
        try self.store(pt, offsetPointer(trace_pointer, stack_trace_ty.structFieldOffset(addresses_field, zcu)), slice);
        try self.store(pt, offsetPointer(trace_pointer, stack_trace_ty.structFieldOffset(index_field, zcu)), try self.encode(pt, try pt.intValue(usize_ty, 0)));
        return trace_pointer;
    }

    fn runFunc(self: *Interpreter, pt: PerThread, func: Index, args: []const Bytes) Error!Bytes {
        const body = self.bodies.getPtr(func) orelse return error.BodyNotCaptured;
        const air = &body.air;
        const line = self.line.?;
        const caller_err_return_trace = line.err_return_trace;
        defer line.err_return_trace = caller_err_return_trace;

        var call: Call = .{
            .frame = try self.arena.allocator().alloc(Bytes, air.instructions.len),
            .args = args,
        };
        line.depth += 1;
        defer {
            line.depth -= 1;
            // ? The first function's locals stay until its result is read back.
            if (line.depth == 0) {
                line.line_locals.appendSlice(self.arena.allocator(), call.locals.items) catch {
                    for (call.locals.items) |id| self.memory.free(id);
                };
            } else for (call.locals.items) |id| self.memory.free(id);
        }
        return switch (try self.runBody(pt, air, &body.liveness, air.getMainBody(), &call)) {
            .@"return" => |value| value,
            .br, .repeat, .dispatch => error.MalformedAir,
        };
    }

    fn runBody(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        liveness: *const Air.Liveness,
        body: []const Air.Inst.Index,
        call: *Call,
    ) Error!Flow {
        const zcu = pt.zcu;
        const ip = &zcu.intern_pool;
        const tags = air.instructions.items(.tag);
        const datas = air.instructions.items(.data);
        const frame = call.frame;
        var next_arg: usize = 0;
        for (body) |inst| {
            const i = @backingInt(inst);
            // * Sema rewrites the allocs and stores of a comptime-resolved local into dead
            // placeholders and leaves them to liveness, so this skips what a backend skips. An
            // unused `arg` still takes its argument's position.
            const unused = liveness.isUnused(inst) and !air.mustLower(inst, ip);
            if (unused and tags[i] != .arg) continue;
            switch (tags[i]) {
                .arg => {
                    frame[i] = call.args[next_arg];
                    next_arg += 1;
                },
                .set_err_return_trace => self.line.?.err_return_trace = try self.pointer(pt, air, datas[i].un_op, frame),
                .err_return_trace => {
                    const ty = air.typeOfIndex(inst, ip);
                    const trace = self.line.?.err_return_trace;
                    // * `@errorReturnTrace()` asks for an optional pointer, and popping a trace's
                    // index for the pointer itself, which only a function with a trace reads.
                    frame[i] = if (ty.zigTypeTag(zcu) == .optional)
                        try self.wrapOptional(pt, ty, if (trace) |ptr| try self.pointerBytes(pt, ptr) else null)
                    else
                        try self.pointerBytes(pt, trace orelse return error.MalformedAir);
                },
                .save_err_return_trace_index => {
                    const ty_pl = datas[i].ty_pl;
                    const ty = air.typeOfIndex(inst, ip);
                    frame[i] = if (self.line.?.err_return_trace) |trace|
                        try self.load(pt, offsetPointer(trace, ty_pl.ty.structFieldOffset(ty_pl.payload, zcu)), ty.abiSize(zcu))
                    else
                        try self.encode(pt, try pt.intValue(ty, 0));
                },
                .call, .call_always_tail, .call_never_tail, .call_never_inline => frame[i] = try self.execCall(pt, air, inst, frame),
                .alloc, .ret_ptr => frame[i] = try self.pointerBytes(pt, try self.allocate(pt, datas[i].ty, call)),
                .store, .store_safe => {
                    const bin_op = datas[i].bin_op;
                    const ptr_ty = air.typeOf(bin_op.lhs, ip);
                    try self.storeTyped(pt, ptr_ty, try self.pointer(pt, air, bin_op.lhs, frame), try self.operandBytes(pt, bin_op.rhs, frame));
                },
                .load => {
                    const ty_op = datas[i].ty_op;
                    frame[i] = try self.loadTyped(pt, air.typeOf(ty_op.operand, ip), try self.pointer(pt, air, ty_op.operand, frame));
                },
                .ret_load => {
                    const un_op = datas[i].un_op;
                    return .{ .@"return" = try self.loadTyped(pt, air.typeOf(un_op, ip), try self.pointer(pt, air, un_op, frame)) };
                },
                .struct_field_ptr => {
                    const extra = air.extraData(Air.StructField, datas[i].ty_pl.payload).data;
                    frame[i] = try self.fieldPtr(pt, air, inst, extra.struct_operand, extra.field_index, frame);
                },
                .struct_field_ptr_index_0 => frame[i] = try self.fieldPtr(pt, air, inst, datas[i].ty_op.operand, 0, frame),
                .struct_field_ptr_index_1 => frame[i] = try self.fieldPtr(pt, air, inst, datas[i].ty_op.operand, 1, frame),
                .struct_field_ptr_index_2 => frame[i] = try self.fieldPtr(pt, air, inst, datas[i].ty_op.operand, 2, frame),
                .struct_field_ptr_index_3 => frame[i] = try self.fieldPtr(pt, air, inst, datas[i].ty_op.operand, 3, frame),
                .field_parent_ptr => {
                    const extra = air.extraData(Air.FieldParentPtr, datas[i].ty_pl.payload).data;
                    const parent_ptr_ty = air.typeOfIndex(inst, ip);
                    const field_ptr_ty = air.typeOf(extra.field_ptr, ip);
                    const field_offset = compiler.codegen.fieldOffset(parent_ptr_ty, field_ptr_ty, extra.field_index, zcu);
                    const field_ptr = try self.pointer(pt, air, extra.field_ptr, frame);
                    frame[i] = try self.pointerBytes(pt, try retreatPointer(field_ptr, field_offset));
                },
                .agg_field_val => {
                    const extra = air.extraData(Air.StructField, datas[i].ty_pl.payload).data;
                    const aggregate_ty = air.typeOf(extra.struct_operand, ip);
                    const aggregate = try self.operandBytes(pt, extra.struct_operand, frame);
                    frame[i] = try self.fieldValue(pt, aggregate_ty, aggregate, extra.field_index);
                },
                .aggregate_init => frame[i] = try self.aggregateInit(pt, air, inst, frame),
                .union_init => {
                    const ty_pl = datas[i].ty_pl;
                    const extra = air.extraData(Air.UnionInit, ty_pl.payload).data;
                    const union_ty = ty_pl.ty;
                    const union_layout = union_ty.unionGetLayout(zcu);
                    var bytes: Bytes = try .init(self.arena.allocator(), union_ty.abiSize(zcu));
                    if (union_layout.tag_size > 0) {
                        const tag = try pt.enumValueFieldIndex(union_ty.unionTagTypeHypothetical(zcu), extra.field_index);
                        try bytes.copy(self.arena.allocator(), union_layout.tagOffset(), try self.encode(pt, tag), 0, union_layout.tag_size);
                    }
                    const payload = try self.operandBytes(pt, extra.init, frame);
                    try bytes.copy(self.arena.allocator(), union_ty.structFieldOffset(0, zcu), payload, 0, payload.data.len);
                    frame[i] = bytes;
                },
                .get_union_tag => {
                    const ty_op = datas[i].ty_op;
                    const union_ty = air.typeOf(ty_op.operand, ip);
                    const union_layout = union_ty.unionGetLayout(zcu);
                    const union_bytes = try self.operandBytes(pt, ty_op.operand, frame);
                    frame[i] = try union_bytes.slice(self.arena.allocator(), union_layout.tagOffset(), union_layout.tag_size);
                },
                .set_union_tag => {
                    const bin_op = datas[i].bin_op;
                    const union_ty = air.typeOf(bin_op.lhs, ip).childType(zcu);
                    const union_layout = union_ty.unionGetLayout(zcu);
                    const union_ptr = try self.pointer(pt, air, bin_op.lhs, frame);
                    // * Setting the tag leaves the payload undefined, as a new active field starts.
                    var bytes: Bytes = try .init(self.arena.allocator(), union_layout.abi_size);
                    try bytes.copy(self.arena.allocator(), union_layout.tagOffset(), try self.operandBytes(pt, bin_op.rhs, frame), 0, union_layout.tag_size);
                    try self.store(pt, union_ptr, bytes);
                },
                .ptr_cast, .error_cast => frame[i] = try self.operandBytes(pt, datas[i].ty_op.operand, frame),
                .int_from_ptr => {
                    const ty_op = datas[i].ty_op;
                    const ptr = try self.pointer(pt, air, ty_op.operand, frame);
                    frame[i] = try self.encode(pt, try pt.intValue(ty_op.ty, ptr.address));
                },
                .ret_addr, .frame_addr => frame[i] = try self.encode(pt, try pt.intValue(air.typeOfIndex(inst, ip), 0)),
                .ptr_from_int => {
                    const ty_op = datas[i].ty_op;
                    const address = try self.scalar(pt, air, ty_op.operand, frame);
                    if (address.isUndef(zcu)) return error.IllegalBehavior;
                    frame[i] = try self.pointerBytes(pt, .{ .allocation = null, .address = address.toUnsignedInt(zcu) });
                },
                .bit_cast => {
                    const ty_op = datas[i].ty_op;
                    frame[i] = try self.bitCast(pt, air.typeOf(ty_op.operand, ip), try self.operandBytes(pt, ty_op.operand, frame), ty_op.ty);
                },
                .bit_cast_safe => {
                    const ty_op = datas[i].ty_op;
                    const result = try self.bitCast(pt, air.typeOf(ty_op.operand, ip), try self.operandBytes(pt, ty_op.operand, frame), ty_op.ty);
                    const value = try layout.readScalar(self.context(pt), ty_op.ty, result, 0);
                    if (!value.isUndef(zcu) and !hasEnumName(pt, value)) try self.safetyPanic(pt, .invalid_enum_value);
                    frame[i] = result;
                },
                inline .int_cast, .int_cast_safe => |tag| {
                    const ty_op = datas[i].ty_op;
                    frame[i] = try self.encode(pt, try self.intCast(pt, try self.scalar(pt, air, ty_op.operand, frame), ty_op.ty, tag));
                },
                .fpext, .fptrunc => {
                    const ty_op = datas[i].ty_op;
                    frame[i] = try self.encode(pt, try (try self.scalar(pt, air, ty_op.operand, frame)).floatCast(ty_op.ty, pt));
                },
                .slice_len => {
                    const slice = try self.operandBytes(pt, datas[i].ty_op.operand, frame);
                    frame[i] = try slice.slice(self.arena.allocator(), layout.pointerSize(zcu), layout.pointerSize(zcu));
                },
                .slice_ptr => {
                    const slice = try self.operandBytes(pt, datas[i].ty_op.operand, frame);
                    frame[i] = try slice.slice(self.arena.allocator(), 0, layout.pointerSize(zcu));
                },
                .ptr_slice_ptr_ptr => frame[i] = try self.pointerBytes(pt, try self.pointer(pt, air, datas[i].ty_op.operand, frame)),
                .ptr_slice_len_ptr => {
                    const slice_ptr = try self.pointer(pt, air, datas[i].ty_op.operand, frame);
                    frame[i] = try self.pointerBytes(pt, offsetPointer(slice_ptr, layout.pointerSize(zcu)));
                },
                .slice => {
                    const bin = air.extraData(Air.Bin, datas[i].ty_pl.payload).data;
                    const ptr = try self.operandBytes(pt, bin.lhs, frame);
                    const len = try self.operandBytes(pt, bin.rhs, frame);
                    var bytes: Bytes = try .init(self.arena.allocator(), 2 * layout.pointerSize(zcu));
                    try bytes.copy(self.arena.allocator(), 0, ptr, 0, ptr.data.len);
                    try bytes.copy(self.arena.allocator(), layout.pointerSize(zcu), len, 0, len.data.len);
                    frame[i] = bytes;
                },
                .memcpy, .memmove => {
                    const bin_op = datas[i].bin_op;
                    const dest_ty = air.typeOf(bin_op.lhs, ip);
                    const dest = try self.operandBytes(pt, bin_op.lhs, frame);
                    const size = try self.indexableLen(pt, dest_ty, dest) * dest_ty.indexableElem(zcu).abiSize(zcu);
                    const source = try self.load(pt, try self.indexablePtr(pt, air.typeOf(bin_op.rhs, ip), try self.operandBytes(pt, bin_op.rhs, frame)), size);
                    try self.store(pt, try self.indexablePtr(pt, dest_ty, dest), source);
                },
                .memset, .memset_safe => {
                    const bin_op = datas[i].bin_op;
                    const dest_ty = air.typeOf(bin_op.lhs, ip);
                    const dest = try self.operandBytes(pt, bin_op.lhs, frame);
                    const elem = try self.operandBytes(pt, bin_op.rhs, frame);
                    const elem_size = dest_ty.indexableElem(zcu).abiSize(zcu);
                    const start = try self.indexablePtr(pt, dest_ty, dest);
                    for (0..@intCast(try self.indexableLen(pt, dest_ty, dest))) |index| {
                        try self.store(pt, offsetPointer(start, index * elem_size), elem);
                    }
                },
                .slice_elem_val, .ptr_elem_val => {
                    const bin_op = datas[i].bin_op;
                    const base_ty = air.typeOf(bin_op.lhs, ip);
                    const elem_ptr = try self.elemPtr(pt, air, base_ty, bin_op.lhs, bin_op.rhs, frame);
                    frame[i] = try self.load(pt, elem_ptr, base_ty.indexableElem(zcu).abiSize(zcu));
                },
                .array_elem_val => {
                    const bin_op = datas[i].bin_op;
                    const array_ty = air.typeOf(bin_op.lhs, ip);
                    const index = (try self.scalar(pt, air, bin_op.rhs, frame)).toUnsignedInt(zcu);
                    frame[i] = try self.elemValue(pt, array_ty, try self.operandBytes(pt, bin_op.lhs, frame), index);
                },
                .slice_elem_ptr, .ptr_elem_ptr => {
                    const bin = air.extraData(Air.Bin, datas[i].ty_pl.payload).data;
                    frame[i] = try self.pointerBytes(pt, try self.elemPtr(pt, air, air.typeOf(bin.lhs, ip), bin.lhs, bin.rhs, frame));
                },
                .array_to_slice => {
                    const ty_op = datas[i].ty_op;
                    const array_len = air.typeOf(ty_op.operand, ip).childType(zcu).arrayLen(zcu);
                    var bytes: Bytes = try .init(self.arena.allocator(), 2 * layout.pointerSize(zcu));
                    try bytes.copy(self.arena.allocator(), 0, try self.operandBytes(pt, ty_op.operand, frame), 0, layout.pointerSize(zcu));
                    try bytes.copy(self.arena.allocator(), layout.pointerSize(zcu), try self.encode(pt, try pt.intValue(.fromInterned(.usize_type), array_len)), 0, layout.pointerSize(zcu));
                    frame[i] = bytes;
                },
                .errunion_payload_ptr_set => {
                    const ty_op = datas[i].ty_op;
                    const payload_ty = air.typeOf(ty_op.operand, ip).childType(zcu).errorUnionPayload(zcu);
                    const eu_ptr = try self.pointer(pt, air, ty_op.operand, frame);
                    const error_offset = compiler.codegen.errUnionErrorOffset(payload_ty, zcu);
                    try self.store(pt, offsetPointer(eu_ptr, error_offset), try self.encode(pt, try pt.intValue(try pt.errorIntType(), 0)));
                    frame[i] = try self.pointerBytes(pt, offsetPointer(eu_ptr, compiler.codegen.errUnionPayloadOffset(payload_ty, zcu)));
                },
                .is_err, .is_non_err, .is_err_ptr, .is_non_err_ptr => {
                    const un_op = datas[i].un_op;
                    const is_ptr = tags[i] == .is_err_ptr or tags[i] == .is_non_err_ptr;
                    const operand_ty = air.typeOf(un_op, ip);
                    const eu_ty = if (is_ptr) operand_ty.childType(zcu) else operand_ty;
                    const eu = if (is_ptr) try self.loadTyped(pt, operand_ty, try self.pointer(pt, air, un_op, frame)) else try self.operandBytes(pt, un_op, frame);
                    const error_value = try self.errorValue(pt, eu_ty, eu);
                    const want_err = tags[i] == .is_err or tags[i] == .is_err_ptr;
                    frame[i] = try self.encode(pt, if (error_value) |value| .makeBool((value != 0) == want_err) else .undef_bool);
                },
                .@"try", .try_cold => {
                    const unwrapped = air.unwrapTry(inst);
                    const eu_ty = air.typeOf(unwrapped.error_union, ip);
                    const eu = try self.operandBytes(pt, unwrapped.error_union, frame);
                    const error_value = try self.errorValue(pt, eu_ty, eu) orelse return error.IllegalBehavior;
                    if (error_value != 0) return self.runBody(pt, air, liveness, unwrapped.else_body, call);
                    frame[i] = try self.payloadOfErrorUnion(pt, eu_ty, eu);
                },
                .try_ptr, .try_ptr_cold => {
                    const unwrapped = air.unwrapTryPtr(inst);
                    const eu_ptr_ty = air.typeOf(unwrapped.error_union_ptr, ip);
                    const eu_ty = eu_ptr_ty.childType(zcu);
                    const eu_ptr = try self.pointer(pt, air, unwrapped.error_union_ptr, frame);
                    const error_value = try self.errorValue(pt, eu_ty, try self.loadTyped(pt, eu_ptr_ty, eu_ptr)) orelse return error.IllegalBehavior;
                    if (error_value != 0) return self.runBody(pt, air, liveness, unwrapped.else_body, call);
                    frame[i] = try self.pointerBytes(pt, offsetPointer(eu_ptr, compiler.codegen.errUnionPayloadOffset(eu_ty.errorUnionPayload(zcu), zcu)));
                },
                .unwrap_errunion_payload => {
                    const ty_op = datas[i].ty_op;
                    frame[i] = try self.payloadOfErrorUnion(pt, air.typeOf(ty_op.operand, ip), try self.operandBytes(pt, ty_op.operand, frame));
                },
                .unwrap_errunion_err, .unwrap_errunion_err_ptr => {
                    const ty_op = datas[i].ty_op;
                    const operand_ty = air.typeOf(ty_op.operand, ip);
                    const is_ptr = tags[i] == .unwrap_errunion_err_ptr;
                    const eu_ty = if (is_ptr) operand_ty.childType(zcu) else operand_ty;
                    const eu = if (is_ptr) try self.loadTyped(pt, operand_ty, try self.pointer(pt, air, ty_op.operand, frame)) else try self.operandBytes(pt, ty_op.operand, frame);
                    const error_offset = compiler.codegen.errUnionErrorOffset(eu_ty.errorUnionPayload(zcu), zcu);
                    frame[i] = try eu.slice(self.arena.allocator(), error_offset, ty_op.ty.abiSize(zcu));
                },
                .unwrap_errunion_payload_ptr => {
                    const ty_op = datas[i].ty_op;
                    const payload_ty = air.typeOf(ty_op.operand, ip).childType(zcu).errorUnionPayload(zcu);
                    const eu_ptr = try self.pointer(pt, air, ty_op.operand, frame);
                    frame[i] = try self.pointerBytes(pt, offsetPointer(eu_ptr, compiler.codegen.errUnionPayloadOffset(payload_ty, zcu)));
                },
                .wrap_errunion_payload => {
                    const ty_op = datas[i].ty_op;
                    const zero_error = try self.encode(pt, try pt.intValue(try pt.errorIntType(), 0));
                    frame[i] = try self.wrapErrorUnion(pt, ty_op.ty, zero_error, try self.operandBytes(pt, ty_op.operand, frame));
                },
                .wrap_errunion_err => {
                    const ty_op = datas[i].ty_op;
                    frame[i] = try self.wrapErrorUnion(pt, ty_op.ty, try self.operandBytes(pt, ty_op.operand, frame), null);
                },
                .optional_payload => {
                    const ty_op = datas[i].ty_op;
                    const optional = try self.operandBytes(pt, ty_op.operand, frame);
                    frame[i] = try optional.slice(self.arena.allocator(), 0, ty_op.ty.abiSize(zcu));
                },
                .optional_payload_ptr => frame[i] = try self.operandBytes(pt, datas[i].ty_op.operand, frame),
                .wrap_optional => {
                    const ty_op = datas[i].ty_op;
                    frame[i] = try self.wrapOptional(pt, ty_op.ty, try self.operandBytes(pt, ty_op.operand, frame));
                },
                .optional_payload_ptr_set => {
                    const ty_op = datas[i].ty_op;
                    const optional_ty = air.typeOf(ty_op.operand, ip).childType(zcu);
                    const optional_ptr = try self.pointer(pt, air, ty_op.operand, frame);
                    // * A pointer-like optional is non-null once its payload is stored; any other
                    // marks itself non-null in the flag byte after its payload.
                    if (!optional_ty.optionalReprIsPayload(zcu)) {
                        const payload_size = optional_ty.optionalChild(zcu).abiSize(zcu);
                        try self.store(pt, offsetPointer(optional_ptr, payload_size), try self.encode(pt, try pt.intValue(.fromInterned(.u8_type), 1)));
                    }
                    frame[i] = try self.pointerBytes(pt, optional_ptr);
                },
                .is_null, .is_non_null, .is_null_ptr, .is_non_null_ptr => {
                    const un_op = datas[i].un_op;
                    const is_ptr = tags[i] == .is_null_ptr or tags[i] == .is_non_null_ptr;
                    const operand_ty = air.typeOf(un_op, ip);
                    const optional_ty = if (is_ptr) operand_ty.childType(zcu) else operand_ty;
                    const optional = if (is_ptr) try self.loadTyped(pt, operand_ty, try self.pointer(pt, air, un_op, frame)) else try self.operandBytes(pt, un_op, frame);
                    const want_null = tags[i] == .is_null or tags[i] == .is_null_ptr;
                    frame[i] = try self.encode(pt, if (optionalIsNull(pt, optional_ty, optional)) |is_null| .makeBool(is_null == want_null) else .undef_bool);
                },
                inline .add,
                .add_safe,
                .add_optimized,
                .add_wrap,
                .add_sat,
                .sub,
                .sub_safe,
                .sub_optimized,
                .sub_wrap,
                .sub_sat,
                .mul,
                .mul_safe,
                .mul_optimized,
                .mul_wrap,
                .mul_sat,
                .div_float,
                .div_float_optimized,
                .div_trunc,
                .div_trunc_optimized,
                .div_floor,
                .div_floor_optimized,
                .div_ceil,
                .div_ceil_optimized,
                .div_exact,
                .div_exact_optimized,
                .rem,
                .rem_optimized,
                .mod,
                .mod_optimized,
                .bit_and,
                .bit_or,
                .xor,
                .shl,
                .shl_exact,
                .shl_sat,
                .shr,
                .shr_exact,
                .min,
                .max,
                => |tag| frame[i] = try self.encode(pt, try self.binary(pt, air, inst, frame, tag)),
                inline .add_with_overflow,
                .sub_with_overflow,
                .mul_with_overflow,
                .shl_with_overflow,
                => |tag| frame[i] = try self.encode(pt, try self.withOverflow(pt, air, inst, frame, tag)),
                inline .not,
                .neg,
                .neg_optimized,
                .abs,
                .clz,
                .ctz,
                .popcount,
                .byte_swap,
                .bit_reverse,
                .sqrt,
                .sin,
                .cos,
                .tan,
                .exp,
                .exp2,
                .log,
                .log2,
                .log10,
                .floor,
                .ceil,
                .round,
                .trunc_float,
                => |tag| frame[i] = try self.encode(pt, try self.unary(pt, air, inst, frame, tag)),
                .mul_add => {
                    const pl_op = datas[i].pl_op;
                    const bin = air.extraData(Air.Bin, pl_op.payload).data;
                    frame[i] = try self.encode(pt, try self.mulAdd(
                        pt,
                        air.typeOfIndex(inst, ip),
                        try self.scalar(pt, air, bin.lhs, frame),
                        try self.scalar(pt, air, bin.rhs, frame),
                        try self.scalar(pt, air, pl_op.operand, frame),
                    ));
                },
                .trunc => {
                    const ty_op = datas[i].ty_op;
                    const operand_ty = air.typeOf(ty_op.operand, ip);
                    const info = ty_op.ty.scalarType(zcu).intInfo(zcu);
                    const operand = try self.scalar(pt, air, ty_op.operand, frame);
                    frame[i] = try self.encode(pt, try arith.truncate(&self.line.?.sema, operand, operand_ty, ty_op.ty, info.signedness, info.bits));
                },
                inline .int_from_float,
                .int_from_float_optimized,
                .int_from_float_safe,
                .int_from_float_optimized_safe,
                => |tag| {
                    const ty_op = datas[i].ty_op;
                    frame[i] = try self.encode(pt, try self.intFromFloat(pt, try self.scalar(pt, air, ty_op.operand, frame), ty_op.ty, tag));
                },
                .float_from_int => {
                    const ty_op = datas[i].ty_op;
                    frame[i] = try self.encode(pt, try self.floatFromInt(pt, try self.scalar(pt, air, ty_op.operand, frame), ty_op.ty));
                },
                .is_named_enum_value => {
                    const operand = try self.scalar(pt, air, datas[i].un_op, frame);
                    frame[i] = try self.encode(pt, if (operand.isUndef(zcu)) .undef_bool else .makeBool(operand.typeOf(zcu).enumTagFieldIndex(operand, zcu) != null));
                },
                .int_from_error => {
                    const ty_op = datas[i].ty_op;
                    frame[i] = try self.encode(pt, try intFromError(pt, try self.scalar(pt, air, ty_op.operand, frame), ty_op.ty));
                },
                .tag_name => frame[i] = try self.encode(pt, try self.tagName(pt, try self.scalar(pt, air, datas[i].un_op, frame), air.typeOfIndex(inst, ip))),
                .error_name => frame[i] = try self.encode(pt, try self.errorName(pt, try self.scalar(pt, air, datas[i].un_op, frame), air.typeOfIndex(inst, ip))),
                .error_from_int => {
                    const ty_op = datas[i].ty_op;
                    frame[i] = try self.encode(pt, try errorFromInt(pt, try self.scalar(pt, air, ty_op.operand, frame), ty_op.ty));
                },
                .error_set_has_value => {
                    const ty_op = datas[i].ty_op;
                    const error_value = (try self.scalar(pt, air, ty_op.operand, frame)).toUnsignedInt(zcu);
                    const name = layout.errorName(pt, error_value) orelse return error.IllegalBehavior;
                    frame[i] = try self.encode(pt, .makeBool(ty_op.ty.errorSetHasField(name, zcu)));
                },
                .cmp_lte_errors_len => {
                    const error_value = (try self.scalar(pt, air, datas[i].un_op, frame)).toUnsignedInt(zcu);
                    frame[i] = try self.encode(pt, .makeBool(error_value <= layout.errorCount(pt)));
                },
                .trap, .breakpoint => return error.Trap,
                .unreach => return error.IllegalBehavior,
                .block, .dbg_inline_block => {
                    const block_body: []const Air.Inst.Index = if (tags[i] == .block) air.unwrapBlock(inst).body else block_body: {
                        const extra = air.extraData(Air.DbgInlineBlock, datas[i].ty_pl.payload);
                        break :block_body @ptrCast(air.extra.items[extra.end..][0..extra.data.body_len]);
                    };
                    const flow = try self.runBody(pt, air, liveness, block_body, call);
                    switch (flow) {
                        .br => |br| if (br.block == inst) {
                            frame[i] = br.value;
                        } else return flow,
                        .@"return", .repeat, .dispatch => return flow,
                    }
                },
                .loop => while (true) {
                    const flow = try self.runBody(pt, air, liveness, air.unwrapBlock(inst).body, call);
                    switch (flow) {
                        .repeat => |loop_inst| if (loop_inst == inst) continue else return flow,
                        .br => |br| if (br.block == inst) {
                            frame[i] = br.value;
                            break;
                        } else return flow,
                        .@"return", .dispatch => return flow,
                    }
                },
                .repeat => return .{ .repeat = datas[i].repeat.loop_inst },
                inline .cmp_lt,
                .cmp_lt_optimized,
                .cmp_lte,
                .cmp_lte_optimized,
                .cmp_eq,
                .cmp_eq_optimized,
                .cmp_gte,
                .cmp_gte_optimized,
                .cmp_gt,
                .cmp_gt_optimized,
                .cmp_neq,
                .cmp_neq_optimized,
                => |tag| {
                    const bin_op = datas[i].bin_op;
                    frame[i] = try self.encode(pt, try self.compareOperands(pt, air, bin_op.lhs, bin_op.rhs, frame, comptime tag.toCmpOp().?));
                },
                .cmp_vector, .cmp_vector_optimized => {
                    const extra = air.extraData(Air.VectorCmp, datas[i].ty_pl.payload).data;
                    frame[i] = try self.encode(pt, try self.compareOperands(pt, air, extra.lhs, extra.rhs, frame, extra.compareOperator()));
                },
                .cond_br => {
                    const cond_br = air.unwrapCondBr(inst);
                    const condition = try self.scalar(pt, air, cond_br.condition, frame);
                    // ! Branching on an undefined condition is illegal behavior.
                    if (condition.isUndef(zcu)) return error.IllegalBehavior;
                    return self.runBody(pt, air, liveness, if (condition.toBool()) cond_br.then_body else cond_br.else_body, call);
                },
                .switch_br => {
                    const sw = air.unwrapSwitch(inst);
                    const operand = try self.scalar(pt, air, sw.operand, frame);
                    return self.runBody(pt, air, liveness, try self.switchCase(pt, air, sw, operand, frame), call);
                },
                .loop_switch_br => {
                    const sw = air.unwrapSwitch(inst);
                    var operand = try self.scalar(pt, air, sw.operand, frame);
                    while (true) {
                        const flow = try self.runBody(pt, air, liveness, try self.switchCase(pt, air, sw, operand, frame), call);
                        switch (flow) {
                            .dispatch => |dispatch| if (dispatch.block == inst) {
                                operand = try layout.readScalar(self.context(pt), air.typeOf(sw.operand, ip), dispatch.value, 0);
                            } else return flow,
                            .@"return", .br, .repeat => return flow,
                        }
                    }
                },
                .switch_dispatch => {
                    const br = datas[i].br;
                    return .{ .dispatch = .{ .block = br.block_inst, .value = try self.operandBytes(pt, br.operand, frame) } };
                },
                .br => {
                    const br = datas[i].br;
                    return .{ .br = .{ .block = br.block_inst, .value = try self.operandBytes(pt, br.operand, frame) } };
                },
                .ret, .ret_safe => return .{ .@"return" = try self.operandBytes(pt, datas[i].un_op, frame) },
                .dbg_stmt, .dbg_empty_stmt, .dbg_var_ptr, .dbg_var_val, .dbg_arg_inline, .prefetch => {},
                .ptr_add, .ptr_sub => {
                    const bin = air.extraData(Air.Bin, datas[i].ty_pl.payload).data;
                    const ptr_ty = air.typeOfIndex(inst, ip);
                    const ptr = try self.pointer(pt, air, bin.lhs, frame);
                    const offset = (try self.scalar(pt, air, bin.rhs, frame)).toUnsignedInt(zcu) * ptr_ty.indexableElem(zcu).abiSize(zcu);
                    frame[i] = try self.pointerBytes(pt, if (tags[i] == .ptr_add) offsetPointer(ptr, offset) else try retreatPointer(ptr, offset));
                },
                .union_from_enum => {
                    const ty_op = datas[i].ty_op;
                    const tag = try self.scalar(pt, air, ty_op.operand, frame);
                    const payload_ty = ty_op.ty.unionFieldType(tag, zcu) orelse return error.MalformedAir;
                    const payload = try payload_ty.onePossibleValue(pt) orelse return error.MalformedAir;
                    frame[i] = try self.encode(pt, try pt.unionValue(ty_op.ty, tag, payload));
                },
                .runtime_nav_ptr => {
                    const id = try layout.namedAllocation(self.context(pt), .{ .nav = datas[i].ty_nav.nav });
                    frame[i] = try self.pointerBytes(pt, .{ .allocation = id, .address = self.memory.get(id).address });
                },
                .atomic_load => {
                    const atomic_load = datas[i].atomic_load;
                    frame[i] = try self.loadTyped(pt, air.typeOf(atomic_load.ptr, ip), try self.pointer(pt, air, atomic_load.ptr, frame));
                },
                .atomic_store_unordered, .atomic_store_monotonic, .atomic_store_release, .atomic_store_seq_cst => {
                    const bin_op = datas[i].bin_op;
                    const ptr_ty = air.typeOf(bin_op.lhs, ip);
                    try self.storeTyped(pt, ptr_ty, try self.pointer(pt, air, bin_op.lhs, frame), try self.operandBytes(pt, bin_op.rhs, frame));
                },
                .atomic_rmw => {
                    const pl_op = datas[i].pl_op;
                    const extra = air.extraData(Air.AtomicRmw, pl_op.payload).data;
                    const ptr_ty = air.typeOf(pl_op.operand, ip);
                    const ptr = try self.pointer(pt, air, pl_op.operand, frame);
                    const stored = try self.loadTyped(pt, ptr_ty, ptr);
                    // * A run is single-threaded, so ordering has nothing to order.
                    const new_value = if (extra.op() == .Xchg) try self.operandBytes(pt, extra.operand, frame) else new_value: {
                        const elem_ty = ptr_ty.childType(zcu);
                        const old = try layout.readScalar(self.context(pt), elem_ty, stored, 0);
                        break :new_value try self.encode(pt, try self.atomicRmw(pt, elem_ty, old, try self.scalar(pt, air, extra.operand, frame), extra.op()));
                    };
                    try self.storeTyped(pt, ptr_ty, ptr, new_value);
                    frame[i] = stored;
                },
                .cmpxchg_weak, .cmpxchg_strong => {
                    const extra = air.extraData(Air.Cmpxchg, datas[i].ty_pl.payload).data;
                    const ptr_ty = air.typeOf(extra.ptr, ip);
                    const ptr = try self.pointer(pt, air, extra.ptr, frame);
                    const stored = try self.loadTyped(pt, ptr_ty, ptr);
                    // * As compiled code does, the exchange compares the bits: a match stores the new
                    // value and gives null, anything else gives the value it found.
                    const swapped = bytesEqual(stored, try self.operandBytes(pt, extra.expected_value, frame));
                    if (swapped) try self.storeTyped(pt, ptr_ty, ptr, try self.operandBytes(pt, extra.new_value, frame));
                    frame[i] = try self.wrapOptional(pt, air.typeOfIndex(inst, ip), if (swapped) null else stored);
                },
                .splat => {
                    const ty_op = datas[i].ty_op;
                    frame[i] = try self.encode(pt, try pt.aggregateSplatValue(ty_op.ty, try self.scalar(pt, air, ty_op.operand, frame)));
                },
                .array_to_vector => {
                    const ty_op = datas[i].ty_op;
                    const array_ty = air.typeOf(ty_op.operand, ip);
                    const array = try self.operandBytes(pt, ty_op.operand, frame);
                    const elems = try self.arena.allocator().alloc(Index, @intCast(ty_op.ty.vectorLen(zcu)));
                    for (elems, 0..) |*elem, index| {
                        const elem_bytes = try self.elemValue(pt, array_ty, array, index);
                        elem.* = (try layout.readScalar(self.context(pt), array_ty.childType(zcu), elem_bytes, 0)).toIntern();
                    }
                    frame[i] = try self.encode(pt, try pt.aggregateValue(ty_op.ty, elems));
                },
                .reduce, .reduce_optimized => {
                    const reduce_data = datas[i].reduce;
                    const operand_ty = air.typeOf(reduce_data.operand, ip);
                    frame[i] = try self.encode(pt, try self.reduce(pt, try self.scalar(pt, air, reduce_data.operand, frame), operand_ty, reduce_data.operation));
                },
                .select => {
                    const pl_op = datas[i].pl_op;
                    const bin = air.extraData(Air.Bin, pl_op.payload).data;
                    const pred = try self.scalar(pt, air, pl_op.operand, frame);
                    const lhs = try self.scalar(pt, air, bin.lhs, frame);
                    const rhs = try self.scalar(pt, air, bin.rhs, frame);
                    const ty = air.typeOfIndex(inst, ip);
                    const elems = try self.arena.allocator().alloc(Index, ty.vectorLen(zcu));
                    for (elems, 0..) |*elem, index| {
                        const pred_elem = try pred.elemValue(pt, index);
                        elem.* = if (pred_elem.isUndef(zcu))
                            (try pt.undefValue(ty.childType(zcu))).toIntern()
                        else
                            (try (if (pred_elem.toBool()) lhs else rhs).elemValue(pt, index)).toIntern();
                    }
                    frame[i] = try self.encode(pt, try pt.aggregateValue(ty, elems));
                },
                .shuffle_one => {
                    const shuffle = air.unwrapShuffleOne(zcu, inst);
                    const operand = try self.scalar(pt, air, shuffle.operand, frame);
                    const elems = try self.arena.allocator().alloc(Index, shuffle.mask.len);
                    for (elems, shuffle.mask) |*elem, mask_elem| elem.* = switch (mask_elem.unwrap()) {
                        .elem => |index| (try operand.elemValue(pt, index)).toIntern(),
                        .value => |value| value,
                    };
                    frame[i] = try self.encode(pt, try pt.aggregateValue(shuffle.result_ty, elems));
                },
                .shuffle_two => {
                    const shuffle = air.unwrapShuffleTwo(zcu, inst);
                    const operand_a = try self.scalar(pt, air, shuffle.operand_a, frame);
                    const operand_b = try self.scalar(pt, air, shuffle.operand_b, frame);
                    const elems = try self.arena.allocator().alloc(Index, shuffle.mask.len);
                    for (elems, shuffle.mask) |*elem, mask_elem| elem.* = switch (mask_elem.unwrap()) {
                        .a_elem => |index| (try operand_a.elemValue(pt, index)).toIntern(),
                        .b_elem => |index| (try operand_b.elemValue(pt, index)).toIntern(),
                        .undef => (try pt.undefValue(shuffle.result_ty.childType(zcu))).toIntern(),
                    };
                    frame[i] = try self.encode(pt, try pt.aggregateValue(shuffle.result_ty, elems));
                },
                // * Sema resolves these before it finishes a body, and only `Air.Legalize`, which a
                // backend runs, produces the `legalize_*` instructions.
                .inferred_alloc,
                .inferred_alloc_comptime,
                .legalize_compiler_rt_call,
                .legalize_vec_elem_val,
                .legalize_vec_store_elem,
                => return error.MalformedAir,
                .assembly,
                .c_va_arg,
                .c_va_copy,
                .c_va_end,
                .c_va_start,
                .addrspace_cast,
                .wasm_memory_size,
                .wasm_memory_grow,
                .work_item_id,
                .work_group_size,
                .work_group_id,
                .spirv_runtime_array_len,
                => {
                    std.debug.print("unsupported air tag: {t}\n", .{tags[i]});
                    return error.UnsupportedAirTag;
                },
            }
        }
        return error.MalformedAir;
    }

    fn execCall(self: *Interpreter, pt: PerThread, air: *const Air, inst: Air.Inst.Index, frame: []const Bytes) Error!Bytes {
        const zcu = pt.zcu;
        const ip = &zcu.intern_pool;
        const call = air.unwrapCall(inst);
        const callee: Index = if (call.callee.toInterned()) |callee| switch (ip.indexToKey(callee)) {
            .func, .@"extern" => callee,
            .ptr => function: {
                const id = (try layout.pointerOf(self.context(pt), .fromInterned(callee))).allocation orelse return error.CalleeNotCallable;
                break :function self.functionOf(id) orelse return error.CalleeNotCallable;
            },
            else => return error.CalleeNotCallable,
        } else function: {
            const ptr = try self.pointer(pt, air, call.callee, frame);
            const id = ptr.allocation orelse self.memory.find(ptr.address) orelse return error.IllegalBehavior;
            break :function self.functionOf(id) orelse return error.IllegalBehavior;
        };

        switch (ip.indexToKey(callee)) {
            .@"extern" => |ext| {
                const name = ip.getNav(ext.owner_nav).name.toOptional();
                if (name == intrinsics.page_map_name) return self.pageMap(pt, air, call.args, frame);
                if (name == intrinsics.page_unmap_name) return self.pageUnmap(pt, air, call.args, frame);

                const arg_values = try self.arena.allocator().alloc(Value, call.args.len);
                for (call.args, arg_values) |ref, *value| value.* = try self.scalar(pt, air, ref, frame);
                const result = (try intrinsics.handleExtern(pt, ext, arg_values)) orelse return error.UnhandledExtern;
                return self.encode(pt, result);
            },
            else => {},
        }

        // * A parameter with one possible value gets no `arg` instruction: the body uses the value
        // itself (see `Zcu.PerThread.analyzeFuncBodyInner`).
        const args = try self.arena.allocator().alloc(Bytes, call.args.len);
        var arg_count: usize = 0;
        for (call.args) |ref| {
            if (try air.typeOf(ref, ip).onePossibleValue(pt) != null) continue;
            args[arg_count] = try self.operandBytes(pt, ref, frame);
            arg_count += 1;
        }
        return self.runFunc(pt, callee, args[0..arg_count]);
    }

    /// The function whose code `id` holds, if it holds one.
    fn functionOf(self: *Interpreter, id: Memory.Allocation.Id) ?Index {
        const allocation = self.memory.get(id);
        return switch (allocation.origin) {
            .function => |func| func,
            .local, .global, .constant, .heap => null,
        };
    }

    /// Services the page map intrinsic, `fn (len: usize, alignment: usize) ?[*]u8` (see
    /// `prelude.os`): a pointer to a new heap block, or null when the heap can't hold it.
    fn pageMap(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        args: []const Air.Inst.Ref,
        frame: []const Bytes,
    ) Error!Bytes {
        std.debug.assert(args.len == 2);
        const len = try self.definedScalar(pt, air, args[0], frame);
        const alignment_bytes = try self.definedScalar(pt, air, args[1], frame);
        // ? `std.mem.Allocator` maps neither an empty block nor one at an alignment other than a
        // power of two, so either is a broken allocator.
        if (len == 0 or !std.math.isPowerOfTwo(alignment_bytes)) return error.IllegalBehavior;

        const id = self.memory.map(len, .fromByteUnits(alignment_bytes)) orelse
            return self.zeroBytes(layout.pointerSize(pt.zcu));
        return self.pointerBytes(pt, .{ .allocation = id, .address = self.memory.get(id).address });
    }

    /// Services the page unmap intrinsic, `fn (memory: [*]u8, len: usize) void` (see `prelude.os`).
    fn pageUnmap(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        args: []const Air.Inst.Ref,
        frame: []const Bytes,
    ) Error!Bytes {
        std.debug.assert(args.len == 2);
        const ptr = try self.pointer(pt, air, args[0], frame);
        const len = try self.definedScalar(pt, air, args[1], frame);
        try self.memory.unmap(ptr, len);
        return self.zeroBytes(0);
    }

    /// An unsigned integer operand. An undefined one is illegal behavior.
    fn definedScalar(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        ref: Air.Inst.Ref,
        frame: []const Bytes,
    ) Error!u64 {
        const value = try self.scalar(pt, air, ref, frame);
        if (value.isUndef(pt.zcu)) return error.IllegalBehavior;
        return value.toUnsignedInt(pt.zcu);
    }

    /// The bytes of an operand: an interned constant written out, or an earlier result.
    fn operandBytes(self: *Interpreter, pt: PerThread, ref: Air.Inst.Ref, frame: []const Bytes) Error!Bytes {
        if (ref.toInterned()) |ip_index| return self.encode(pt, .fromInterned(ip_index));
        return frame[@backingInt(ref.toIndex().?)];
    }

    /// An operand read back as a compiler value, for the compiler's folds: an interned constant as
    /// it is, an earlier result through `layout.readScalar`.
    fn scalar(self: *Interpreter, pt: PerThread, air: *const Air, ref: Air.Inst.Ref, frame: []const Bytes) Error!Value {
        if (ref.toInterned()) |ip_index| return .fromInterned(ip_index);
        const ty = air.typeOf(ref, &pt.zcu.intern_pool);
        return layout.readScalar(self.context(pt), ty, frame[@backingInt(ref.toIndex().?)], 0);
    }

    /// The pointer an operand holds. An undefined pointer is illegal behavior.
    fn pointer(self: *Interpreter, pt: PerThread, air: *const Air, ref: Air.Inst.Ref, frame: []const Bytes) Error!Pointer {
        _ = air;
        if (ref.toInterned()) |ip_index| {
            const value: Value = .fromInterned(ip_index);
            if (value.isUndef(pt.zcu)) return error.IllegalBehavior;
            return switch (pt.zcu.intern_pool.indexToKey(ip_index)) {
                .ptr => layout.pointerOf(self.context(pt), value),
                else => layout.readPointer(self.context(pt), try self.encode(pt, value), 0),
            };
        }
        return layout.readPointer(self.context(pt), frame[@backingInt(ref.toIndex().?)], 0);
    }

    fn encode(self: *Interpreter, pt: PerThread, value: Value) Error!Bytes {
        return layout.encode(self.context(pt), value);
    }

    fn pointerBytes(self: *Interpreter, pt: PerThread, ptr: Pointer) Error!Bytes {
        var bytes: Bytes = try .init(self.arena.allocator(), layout.pointerSize(pt.zcu));
        try layout.writePointer(self.context(pt), self.arena.allocator(), &bytes, 0, ptr);
        return bytes;
    }

    /// `len` defined zero bytes.
    fn zeroBytes(self: *Interpreter, len: u64) Error!Bytes {
        var bytes: Bytes = try .init(self.arena.allocator(), len);
        @memset(bytes.data, 0);
        bytes.setDefined(0, len, true);
        return bytes;
    }

    /// A new local of the type `ptr_ty` points to, freed when `call` returns.
    fn allocate(self: *Interpreter, pt: PerThread, ptr_ty: Type, call: *Call) Error!Pointer {
        const zcu = pt.zcu;
        const elem_ty = ptr_ty.childType(zcu);
        const id = try self.memory.allocate(.{ .local = elem_ty }, elem_ty.abiSize(zcu), ptr_ty.ptrAlignment(zcu));
        try call.locals.append(self.arena.allocator(), id);
        return .{ .allocation = id, .address = self.memory.get(id).address };
    }

    /// The `len` bytes `ptr` addresses, after `Memory.resolve` checks the access.
    fn load(self: *Interpreter, pt: PerThread, ptr: Pointer, len: u64) Error!Bytes {
        _ = pt;
        if (len == 0) return .init(self.arena.allocator(), 0);
        const place = try self.memory.resolve(ptr, len, .read);
        return self.memory.get(place.id).bytes.slice(self.arena.allocator(), place.offset, len);
    }

    /// Stores `bytes` where `ptr` addresses, after `Memory.resolve` checks the access.
    fn store(self: *Interpreter, pt: PerThread, ptr: Pointer, bytes: Bytes) Error!void {
        _ = pt;
        if (bytes.data.len == 0) return;
        const place = try self.memory.resolve(ptr, bytes.data.len, .write);
        try self.memory.get(place.id).bytes.copy(self.gpa, place.offset, bytes, 0, bytes.data.len);
    }

    /// Loads the value a pointer of type `ptr_ty` addresses. A pointer to a vector element addresses
    /// the whole vector and reads one element of it, and a bit pointer reads its field from the host
    /// integer it addresses, as comptime reads them (see `comptime_ptr_access.loadComptimePtr`).
    fn loadTyped(self: *Interpreter, pt: PerThread, ptr_ty: Type, ptr: Pointer) Error!Bytes {
        const zcu = pt.zcu;
        const info = ptr_ty.ptrInfo(zcu);
        const elem_ty = ptr_ty.childType(zcu);
        if (info.packed_offset.host_size == 0) return self.load(pt, ptr, elem_ty.abiSize(zcu));
        if (info.flags.vector_index != .none) {
            const vector_ty = try self.hostVectorType(pt, info);
            const vector = try self.load(pt, ptr, vector_ty.abiSize(zcu));
            return self.elemValue(pt, vector_ty, vector, @backingInt(info.flags.vector_index));
        }
        const host = try self.load(pt, ptr, info.packed_offset.host_size);
        if (!host.isDefined(0, host.data.len)) return self.encode(pt, try pt.undefValue(elem_ty));
        return self.encode(pt, try Value.readFromPackedMemory(elem_ty, pt, host.data, info.packed_offset.bit_offset));
    }

    /// Stores through a pointer of type `ptr_ty`. A pointer to a vector element replaces that
    /// element of the vector it addresses, and a bit pointer writes its field into the host integer
    /// it addresses, as comptime stores them (see `comptime_ptr_access.storeComptimePtr`).
    fn storeTyped(self: *Interpreter, pt: PerThread, ptr_ty: Type, ptr: Pointer, bytes: Bytes) Error!void {
        const zcu = pt.zcu;
        const info = ptr_ty.ptrInfo(zcu);
        if (info.packed_offset.host_size == 0) return self.store(pt, ptr, bytes);
        const elem_ty = ptr_ty.childType(zcu);
        if (info.flags.vector_index != .none) {
            const vector_ty = try self.hostVectorType(pt, info);
            const index: u64 = @backingInt(info.flags.vector_index);
            var vector = try self.load(pt, ptr, vector_ty.abiSize(zcu));
            if (elem_ty.toIntern() == .bool_type) {
                // * A `bool` vector's elements are bits, which the compiler places.
                const old = try layout.readScalar(self.context(pt), vector_ty, vector, 0);
                const elems = try self.arena.allocator().alloc(Index, @intCast(vector_ty.vectorLen(zcu)));
                for (elems, 0..) |*elem, elem_index| elem.* = (try old.elemValue(pt, elem_index)).toIntern();
                elems[@intCast(index)] = (try layout.readScalar(self.context(pt), elem_ty, bytes, 0)).toIntern();
                vector = try self.encode(pt, try pt.aggregateValue(vector_ty, elems));
            } else try vector.copy(self.arena.allocator(), index * elem_ty.abiSize(zcu), bytes, 0, bytes.data.len);
            return self.store(pt, ptr, vector);
        }
        var host = try self.load(pt, ptr, info.packed_offset.host_size);
        const value = try layout.readScalar(self.context(pt), elem_ty, bytes, 0);
        value.writeToPackedMemory(zcu, host.data, info.packed_offset.bit_offset);
        host.setDefined(0, host.data.len, !value.isUndef(zcu));
        if (value.isUndef(zcu)) @memset(host.data, 0xaa);
        try self.store(pt, ptr, host);
    }

    /// The vector a pointer to one of its elements addresses: `host_size` elements of the pointee
    /// type. An index past them is illegal behavior, as comptime access rejects it.
    fn hostVectorType(self: *Interpreter, pt: PerThread, info: compiler.InternPool.Key.PtrType) Error!Type {
        _ = self;
        if (@backingInt(info.flags.vector_index) >= info.packed_offset.host_size) return error.IllegalBehavior;
        return pt.vectorType(.{ .len = info.packed_offset.host_size, .child = info.child });
    }

    /// A pointer to field `field_index` of what the operand `base` points to, at the offset a
    /// backend gives it (see `codegen.fieldOffset`).
    fn fieldPtr(self: *Interpreter, pt: PerThread, air: *const Air, inst: Air.Inst.Index, base: Air.Inst.Ref, field_index: u32, frame: []const Bytes) Error!Bytes {
        const zcu = pt.zcu;
        const ip = &zcu.intern_pool;
        const base_ptr_ty = air.typeOf(base, ip);
        const field_ptr_ty = air.typeOfIndex(inst, ip);
        const offset = compiler.codegen.fieldOffset(base_ptr_ty, field_ptr_ty, field_index, zcu);
        return self.pointerBytes(pt, offsetPointer(try self.pointer(pt, air, base, frame), offset));
    }

    /// Field `field_index` of an aggregate value: a struct or tuple field at its offset, a union's
    /// payload, or a bitpack field read out of the backing integer by the compiler.
    fn fieldValue(self: *Interpreter, pt: PerThread, aggregate_ty: Type, aggregate: Bytes, field_index: u32) Error!Bytes {
        const zcu = pt.zcu;
        if (aggregate_ty.containerLayout(zcu) == .@"bitpack") {
            const value = try layout.readScalar(self.context(pt), aggregate_ty, aggregate, 0);
            return self.encode(pt, try value.fieldValue(pt, field_index));
        }
        if (aggregate_ty.zigTypeTag(zcu) == .@"struct" and aggregate_ty.structFieldIsComptime(field_index, zcu)) {
            return self.encode(pt, (try aggregate_ty.structFieldValueComptime(pt, field_index)).?);
        }
        const field_ty = aggregate_ty.fieldType(field_index, zcu);
        return aggregate.slice(self.arena.allocator(), aggregate_ty.structFieldOffset(field_index, zcu), field_ty.abiSize(zcu));
    }

    /// Builds an array, vector, struct or tuple from its elements, each at its offset. A `bool`
    /// vector or a bitpack struct is built as a compiler value, whose bits the compiler places.
    fn aggregateInit(self: *Interpreter, pt: PerThread, air: *const Air, inst: Air.Inst.Index, frame: []const Bytes) Error!Bytes {
        const zcu = pt.zcu;
        const ty_pl = air.instructions.items(.data)[@backingInt(inst)].ty_pl;
        const ty = ty_pl.ty;
        const len: usize = @intCast(ty.arrayLenIp(&zcu.intern_pool));
        const refs: []const Air.Inst.Ref = @ptrCast(air.extra.items[ty_pl.payload..][0..len]);
        const is_indexed = ty.zigTypeTag(zcu) == .array or ty.zigTypeTag(zcu) == .vector;
        const is_bool_vector = ty.zigTypeTag(zcu) == .vector and ty.childType(zcu).toIntern() == .bool_type;
        if (is_bool_vector or (!is_indexed and ty.containerLayout(zcu) == .@"bitpack")) {
            const elems = try self.arena.allocator().alloc(Index, len);
            for (refs, elems) |ref, *elem| elem.* = (try self.scalar(pt, air, ref, frame)).toIntern();
            return self.encode(pt, try pt.aggregateValue(ty, elems));
        }

        var bytes: Bytes = try .init(self.arena.allocator(), ty.abiSize(zcu));
        for (refs, 0..) |ref, index| {
            if (!is_indexed and (ty.structFieldIsComptime(index, zcu) or !ty.fieldType(index, zcu).hasRuntimeBits(zcu))) continue;
            const offset = if (is_indexed) index * ty.childType(zcu).abiSize(zcu) else ty.structFieldOffset(index, zcu);
            const elem = try self.operandBytes(pt, ref, frame);
            try bytes.copy(self.arena.allocator(), offset, elem, 0, elem.data.len);
        }
        if (ty.zigTypeTag(zcu) == .array) if (ty.sentinel(zcu)) |sentinel| {
            const sentinel_bytes = try self.encode(pt, sentinel);
            try bytes.copy(self.arena.allocator(), len * ty.childType(zcu).abiSize(zcu), sentinel_bytes, 0, sentinel_bytes.data.len);
        };
        return bytes;
    }

    /// Element `index` of an array or vector value. A `bool` vector's elements are bits, which the
    /// compiler reads.
    fn elemValue(self: *Interpreter, pt: PerThread, aggregate_ty: Type, aggregate: Bytes, index: u64) Error!Bytes {
        const zcu = pt.zcu;
        const elem_ty = aggregate_ty.childType(zcu);
        if (aggregate_ty.zigTypeTag(zcu) == .vector and elem_ty.toIntern() == .bool_type) {
            const vector = try layout.readScalar(self.context(pt), aggregate_ty, aggregate, 0);
            return self.encode(pt, try vector.elemValue(pt, @intCast(index)));
        }
        const elem_size = elem_ty.abiSize(zcu);
        if ((index + 1) * elem_size > aggregate.data.len) return error.IllegalBehavior;
        return aggregate.slice(self.arena.allocator(), index * elem_size, elem_size);
    }

    /// A pointer to element `index` of what `base` points into: a slice's elements, or a many- or
    /// array pointer's.
    fn elemPtr(self: *Interpreter, pt: PerThread, air: *const Air, base_ty: Type, base: Air.Inst.Ref, index: Air.Inst.Ref, frame: []const Bytes) Error!Pointer {
        const zcu = pt.zcu;
        const start = try self.indexablePtr(pt, base_ty, try self.operandBytes(pt, base, frame));
        const offset = (try self.scalar(pt, air, index, frame)).toUnsignedInt(zcu) * base_ty.indexableElem(zcu).abiSize(zcu);
        return offsetPointer(start, offset);
    }

    /// The pointer to the first element of an indexable operand: a slice's pointer, or the pointer
    /// itself.
    fn indexablePtr(self: *Interpreter, pt: PerThread, ty: Type, bytes: Bytes) Error!Pointer {
        _ = ty;
        return layout.readPointer(self.context(pt), bytes, 0);
    }

    /// How many elements an indexable operand addresses: a slice's length, or a pointer to an
    /// array's length.
    fn indexableLen(self: *Interpreter, pt: PerThread, ty: Type, bytes: Bytes) Error!u64 {
        const zcu = pt.zcu;
        if (ty.isSlice(zcu)) {
            const len = try layout.readScalar(self.context(pt), .fromInterned(.usize_type), bytes, layout.pointerSize(zcu));
            if (len.isUndef(zcu)) return error.IllegalBehavior;
            return len.toUnsignedInt(zcu);
        }
        return ty.childType(zcu).arrayLen(zcu);
    }

    /// Reinterprets bytes as `dest_ty`. Types of one size share their bytes, pointers' provenance
    /// included; types of different sizes but one bit size pass through the compiler's packed
    /// layout, as `Sema.bitCastVal` does.
    fn bitCast(self: *Interpreter, pt: PerThread, source_ty: Type, bytes: Bytes, dest_ty: Type) Error!Bytes {
        const zcu = pt.zcu;
        if (source_ty.abiSize(zcu) == dest_ty.abiSize(zcu)) return bytes;
        const value = try layout.readScalar(self.context(pt), source_ty, bytes, 0);
        if (value.isUndef(zcu)) return self.encode(pt, try pt.undefValue(dest_ty));
        const buffer = try self.arena.allocator().alloc(u8, @intCast((dest_ty.bitSize(zcu) + 7) / 8));
        @memset(buffer, 0);
        value.writeToPackedMemory(zcu, buffer, 0);
        return self.encode(pt, try Value.readFromPackedMemory(dest_ty, pt, buffer, 0));
    }

    /// The error integer an error union holds, or null when it is undefined.
    fn errorValue(self: *Interpreter, pt: PerThread, eu_ty: Type, eu: Bytes) Error!?u64 {
        const zcu = pt.zcu;
        const error_offset = compiler.codegen.errUnionErrorOffset(eu_ty.errorUnionPayload(zcu), zcu);
        const error_value = try layout.readScalar(self.context(pt), try pt.errorIntType(), eu, error_offset);
        if (error_value.isUndef(zcu)) return null;
        return error_value.toUnsignedInt(zcu);
    }

    fn payloadOfErrorUnion(self: *Interpreter, pt: PerThread, eu_ty: Type, eu: Bytes) Error!Bytes {
        const zcu = pt.zcu;
        const payload_ty = eu_ty.errorUnionPayload(zcu);
        return eu.slice(self.arena.allocator(), compiler.codegen.errUnionPayloadOffset(payload_ty, zcu), payload_ty.abiSize(zcu));
    }

    /// An error union of type `eu_ty` holding `error_bytes` and, for the non-error state, `payload`.
    fn wrapErrorUnion(self: *Interpreter, pt: PerThread, eu_ty: Type, error_bytes: Bytes, payload: ?Bytes) Error!Bytes {
        const zcu = pt.zcu;
        const payload_ty = eu_ty.errorUnionPayload(zcu);
        var bytes: Bytes = try .init(self.arena.allocator(), eu_ty.abiSize(zcu));
        try bytes.copy(self.arena.allocator(), compiler.codegen.errUnionErrorOffset(payload_ty, zcu), error_bytes, 0, error_bytes.data.len);
        if (payload) |payload_bytes| {
            try bytes.copy(self.arena.allocator(), compiler.codegen.errUnionPayloadOffset(payload_ty, zcu), payload_bytes, 0, payload_bytes.data.len);
        }
        return bytes;
    }

    /// An optional of type `optional_ty` holding `payload`, or null. A pointer-like optional is its
    /// payload, null as zero bytes; any other has a flag byte after its payload (see
    /// `codegen.generateSymbol`).
    fn wrapOptional(self: *Interpreter, pt: PerThread, optional_ty: Type, payload: ?Bytes) Error!Bytes {
        const zcu = pt.zcu;
        const size = optional_ty.abiSize(zcu);
        if (optional_ty.optionalReprIsPayload(zcu)) return payload orelse self.zeroBytes(size);
        const payload_size = optional_ty.optionalChild(zcu).abiSize(zcu);
        var bytes: Bytes = try .init(self.arena.allocator(), size);
        if (payload) |payload_bytes| try bytes.copy(self.arena.allocator(), 0, payload_bytes, 0, payload_size);
        bytes.data[@intCast(payload_size)] = @intFromBool(payload != null);
        bytes.setDefined(payload_size, 1, true);
        return bytes;
    }

    /// Compares two operands, through their addresses for pointers and the compiler's folds for
    /// anything else (see `compare`).
    fn compareOperands(self: *Interpreter, pt: PerThread, air: *const Air, lhs: Air.Inst.Ref, rhs: Air.Inst.Ref, frame: []const Bytes, op: std.math.CompareOperator) Error!Value {
        const zcu = pt.zcu;
        const ty = air.typeOf(lhs, &zcu.intern_pool);
        if (ty.isPtrAtRuntime(zcu)) {
            const lhs_ptr = try self.pointer(pt, air, lhs, frame);
            const rhs_ptr = try self.pointer(pt, air, rhs, frame);
            return .makeBool(std.math.order(lhs_ptr.address, rhs_ptr.address).compare(op));
        }
        return self.compare(pt, try self.scalar(pt, air, lhs, frame), try self.scalar(pt, air, rhs, frame), ty, op);
    }

    fn binary(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
        comptime tag: Air.Inst.Tag,
    ) Error!Value {
        const zcu = pt.zcu;
        const bin_op = air.instructions.items(.data)[@backingInt(inst)].bin_op;
        const lhs = try self.scalar(pt, air, bin_op.lhs, frame);
        const rhs = try self.scalar(pt, air, bin_op.rhs, frame);
        const ty = air.typeOfIndex(inst, &zcu.intern_pool);
        const rhs_ty = air.typeOf(bin_op.rhs, &zcu.intern_pool);
        if (ty.zigTypeTag(zcu) != .vector) return self.binaryScalar(pt, tag, ty, rhs_ty, lhs, rhs);

        // ? A shift may take one amount for every element.
        const rhs_is_vector = rhs_ty.zigTypeTag(zcu) == .vector;
        const elems = try self.arena.allocator().alloc(Index, ty.vectorLen(zcu));
        for (elems, 0..) |*elem, index| {
            const lhs_elem = try lhs.elemValue(pt, index);
            const rhs_elem = if (rhs_is_vector) try rhs.elemValue(pt, index) else rhs;
            const result = try self.binaryScalar(pt, tag, ty.childType(zcu), rhs_ty.scalarType(zcu), lhs_elem, rhs_elem);
            elem.* = result.toIntern();
        }
        return pt.aggregateValue(ty, elems);
    }

    /// Applies a binary instruction to scalars through the compiler's comptime primitives (see
    /// `arith`), under the runtime's rules: an undefined operand gives an undefined result, an
    /// overflowing `*_safe` instruction panics as a backend's safety check does (see
    /// `safetyPanic`), and operands outside the instruction's contract stop the run (see
    /// `error.IllegalBehavior`).
    fn binaryScalar(
        self: *Interpreter,
        pt: PerThread,
        comptime tag: Air.Inst.Tag,
        ty: Type,
        rhs_ty: Type,
        lhs: Value,
        rhs: Value,
    ) Error!Value {
        const zcu = pt.zcu;
        const sema = &self.line.?.sema;
        if (lhs.isUndef(zcu) or rhs.isUndef(zcu)) return pt.undefValue(ty);

        const is_float = ty.isRuntimeFloat();
        switch (tag) {
            .add,
            .add_safe,
            .add_optimized,
            .add_wrap,
            .sub,
            .sub_safe,
            .sub_optimized,
            .sub_wrap,
            .mul,
            .mul_safe,
            .mul_optimized,
            .mul_wrap,
            => {
                const floatOp, const intOp = comptime switch (tag) {
                    .add, .add_safe, .add_optimized, .add_wrap => .{ arith.floatAdd, arith.intAddWithOverflow },
                    .sub, .sub_safe, .sub_optimized, .sub_wrap => .{ arith.floatSub, arith.intSubWithOverflow },
                    .mul, .mul_safe, .mul_optimized, .mul_wrap => .{ arith.floatMul, arith.intMulWithOverflow },
                    else => unreachable,
                };
                if (is_float) return floatOp(sema, lhs, rhs, ty);
                const result = try intOp(sema, lhs, rhs, ty);
                if (!result.overflow) return result.wrapped_result;
                return switch (tag) {
                    .add_safe, .sub_safe, .mul_safe => try self.safetyPanic(pt, .integer_overflow),
                    .add_wrap, .sub_wrap, .mul_wrap => result.wrapped_result,
                    else => error.IllegalBehavior,
                };
            },
            .add_sat => return arith.intAddSat(sema, lhs, rhs, ty),
            .sub_sat => return arith.intSubSat(sema, lhs, rhs, ty),
            .mul_sat => return arith.intMulSat(sema, lhs, rhs, ty),
            .div_float, .div_float_optimized => return arith.floatDiv(sema, lhs, rhs, ty),
            .div_trunc, .div_trunc_optimized, .div_floor, .div_floor_optimized, .div_ceil, .div_ceil_optimized => {
                const floatOp, const intOp = comptime switch (tag) {
                    .div_trunc, .div_trunc_optimized => .{ arith.floatDivTrunc, arith.intDivTrunc },
                    .div_floor, .div_floor_optimized => .{ arith.floatDivFloor, arith.intDivFloor },
                    .div_ceil, .div_ceil_optimized => .{ arith.floatDivCeil, arith.intDivCeil },
                    else => unreachable,
                };
                if (is_float) return floatOp(sema, lhs, rhs, ty);
                // ! A zero divisor is the one input the integer division primitives can't take.
                if (rhs.eqlScalarNum(.zero_comptime_int, zcu)) return error.IllegalBehavior;
                const result = try intOp(sema, lhs, rhs, ty);
                // * The one overflowing quotient is the type's minimum divided by -1.
                if (result.overflow) return error.IllegalBehavior;
                return result.val;
            },
            .div_exact, .div_exact_optimized => {
                if (rhs.eqlScalarNum(.zero_comptime_int, zcu)) return error.IllegalBehavior;
                if (is_float) {
                    if (!arith.floatDivIsExact(sema, lhs, rhs, ty)) return error.IllegalBehavior;
                    return arith.floatDivTrunc(sema, lhs, rhs, ty);
                }
                return switch (try arith.intDivExact(sema, lhs, rhs, ty)) {
                    .remainder, .overflow => error.IllegalBehavior,
                    .success => |val| val,
                };
            },
            .rem, .rem_optimized, .mod, .mod_optimized => {
                const floatOp, const intOp = comptime switch (tag) {
                    .rem, .rem_optimized => .{ arith.floatRem, arith.intRem },
                    .mod, .mod_optimized => .{ arith.floatMod, arith.intMod },
                    else => unreachable,
                };
                if (is_float) return floatOp(sema, lhs, rhs, ty);
                if (rhs.eqlScalarNum(.zero_comptime_int, zcu)) return error.IllegalBehavior;
                return intOp(sema, lhs, rhs, ty);
            },
            .bit_and => return arith.intBitwiseAnd(sema, lhs, rhs, ty),
            .bit_or => return arith.intBitwiseOr(sema, lhs, rhs, ty),
            .xor => return arith.intBitwiseXor(sema, lhs, rhs, ty),
            .shl_sat => return arith.intShlSat(sema, ty, lhs, rhs),
            .shl, .shl_exact, .shr, .shr_exact => {
                const shift_amount = rhs.toUnsignedInt(zcu);
                // ! The shift primitives report an amount as wide as the operand as a compile error.
                if (shift_amount >= ty.intInfo(zcu).bits) return error.IllegalBehavior;
                const block = &self.line.?.block;
                switch (tag) {
                    .shl => return arith.intShl(sema, block, ty, lhs, rhs, .unneeded, null),
                    .shl_exact => {
                        const result = try arith.intShlWithOverflow(sema, block, ty, lhs, rhs, .unneeded, true, null);
                        if (result.overflow) return error.IllegalBehavior;
                        return result.val;
                    },
                    .shr, .shr_exact => {
                        // * Below the operand's bit width, so it fits any `usize`.
                        const shift_bits: usize = @intCast(shift_amount);
                        var lhs_space: Value.BigIntSpace = undefined;
                        const shifted_out_ones = lhs.toBigInt(&lhs_space, zcu).ctz(shift_bits) < shift_bits;
                        // ! `intShr` reports bits an exact shift loses as a compile error.
                        if (tag == .shr_exact and shifted_out_ones) return error.IllegalBehavior;
                        const op: arith.ShrOp = if (tag == .shr) .shr else .shr_exact;
                        return arith.intShr(sema, block, ty, rhs_ty, lhs, rhs, .unneeded, .unneeded, op, null);
                    },
                    else => comptime unreachable,
                }
            },
            .min => return Value.numberMin(lhs, rhs, zcu),
            .max => return Value.numberMax(lhs, rhs, zcu),
            else => @compileError("not a binary instruction"),
        }
    }

    /// Applies `@addWithOverflow`, `@subWithOverflow`, `@mulWithOverflow` or `@shlWithOverflow`,
    /// element by element for a vector, giving the wrapped result and an overflow bit (see
    /// `Zcu.PerThread.overflowArithmeticTupleType`). An undefined operand gives an undefined result
    /// and bit.
    fn withOverflow(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
        comptime tag: Air.Inst.Tag,
    ) Error!Value {
        const zcu = pt.zcu;
        const extra = air.extraData(Air.Bin, air.instructions.items(.data)[@backingInt(inst)].ty_pl.payload).data;
        const lhs = try self.scalar(pt, air, extra.lhs, frame);
        const rhs = try self.scalar(pt, air, extra.rhs, frame);
        const ty = air.typeOf(extra.lhs, &zcu.intern_pool);
        const tuple_ty = air.typeOfIndex(inst, &zcu.intern_pool);
        if (ty.zigTypeTag(zcu) != .vector) {
            const result = try self.withOverflowScalar(pt, tag, ty, lhs, rhs);
            return pt.aggregateValue(tuple_ty, &.{ result.wrapped_result.toIntern(), result.overflow_bit.toIntern() });
        }

        const len = ty.vectorLen(zcu);
        const wrapped_results = try self.arena.allocator().alloc(Index, len);
        const overflow_bits = try self.arena.allocator().alloc(Index, len);
        for (wrapped_results, overflow_bits, 0..) |*wrapped_result, *overflow_bit, index| {
            const lhs_elem = try lhs.elemValue(pt, index);
            const rhs_elem = try rhs.elemValue(pt, index);
            const result = try self.withOverflowScalar(pt, tag, ty.childType(zcu), lhs_elem, rhs_elem);
            wrapped_result.* = result.wrapped_result.toIntern();
            overflow_bit.* = result.overflow_bit.toIntern();
        }
        return pt.aggregateValue(tuple_ty, &.{
            (try pt.aggregateValue(ty, wrapped_results)).toIntern(),
            (try pt.aggregateValue(tuple_ty.fieldType(1, zcu), overflow_bits)).toIntern(),
        });
    }

    fn withOverflowScalar(
        self: *Interpreter,
        pt: PerThread,
        comptime tag: Air.Inst.Tag,
        ty: Type,
        lhs: Value,
        rhs: Value,
    ) Error!Value.OverflowArithmeticResult {
        const zcu = pt.zcu;
        const sema = &self.line.?.sema;
        if (lhs.isUndef(zcu) or rhs.isUndef(zcu)) return .{
            .overflow_bit = .undef_u1,
            .wrapped_result = try pt.undefValue(ty),
        };

        const overflow: bool, const wrapped_result: Value = switch (tag) {
            .add_with_overflow, .sub_with_overflow, .mul_with_overflow => result: {
                const intOp = comptime switch (tag) {
                    .add_with_overflow => arith.intAddWithOverflow,
                    .sub_with_overflow => arith.intSubWithOverflow,
                    .mul_with_overflow => arith.intMulWithOverflow,
                    else => unreachable,
                };
                const result = try intOp(sema, lhs, rhs, ty);
                break :result .{ result.overflow, result.wrapped_result };
            },
            .shl_with_overflow => result: {
                // ! The shift primitives report an amount as wide as the operand as a compile error.
                if (rhs.toUnsignedInt(zcu) >= ty.intInfo(zcu).bits) return error.IllegalBehavior;
                const block = &self.line.?.block;
                const result = try arith.intShlWithOverflow(sema, block, ty, lhs, rhs, .unneeded, true, null);
                break :result .{ result.overflow, result.val };
            },
            else => @compileError("not an overflow arithmetic instruction"),
        };
        return .{ .overflow_bit = if (overflow) .one_u1 else .zero_u1, .wrapped_result = wrapped_result };
    }

    /// Applies a unary instruction, element by element for a vector, through the compiler's comptime
    /// folds. An undefined operand gives an undefined result.
    fn unary(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
        comptime tag: Air.Inst.Tag,
    ) Error!Value {
        const zcu = pt.zcu;
        const data = air.instructions.items(.data)[@backingInt(inst)];
        // * The bit counts, `abs` and `not` carry their result type; the float operations give the
        // operand's.
        const operand_ref: Air.Inst.Ref, const ty: Type = switch (tag) {
            .not, .abs, .clz, .ctz, .popcount, .byte_swap, .bit_reverse => .{ data.ty_op.operand, data.ty_op.ty },
            else => .{ data.un_op, air.typeOf(data.un_op, &zcu.intern_pool) },
        };
        const operand_value = try self.scalar(pt, air, operand_ref, frame);
        const operand_ty = air.typeOf(operand_ref, &zcu.intern_pool);
        if (ty.zigTypeTag(zcu) != .vector) return self.unaryScalar(pt, tag, ty, operand_ty, operand_value);

        const elems = try self.arena.allocator().alloc(Index, ty.vectorLen(zcu));
        for (elems, 0..) |*elem, index| {
            const operand_elem = try operand_value.elemValue(pt, index);
            const result = try self.unaryScalar(pt, tag, ty.childType(zcu), operand_ty.childType(zcu), operand_elem);
            elem.* = result.toIntern();
        }
        return pt.aggregateValue(ty, elems);
    }

    fn unaryScalar(
        self: *Interpreter,
        pt: PerThread,
        comptime tag: Air.Inst.Tag,
        ty: Type,
        operand_ty: Type,
        operand_value: Value,
    ) Error!Value {
        const zcu = pt.zcu;
        const sema = &self.line.?.sema;
        if (operand_value.isUndef(zcu)) return pt.undefValue(ty);
        return switch (tag) {
            .not => arith.intBitwiseNot(sema, operand_value, ty),
            .neg, .neg_optimized => arith.floatNeg(sema, operand_value, ty),
            .abs => Value.absScalar(operand_value, operand_ty, pt, self.arena.allocator()),
            .clz => pt.intValue(ty, operand_value.clz(operand_ty, zcu)),
            .ctz => pt.intValue(ty, operand_value.ctz(operand_ty, zcu)),
            .popcount => pt.intValue(ty, operand_value.popCount(operand_ty, zcu)),
            .byte_swap => arith.intByteSwap(sema, operand_value, ty),
            .bit_reverse => arith.intBitReverse(sema, operand_value, ty),
            .sqrt => Value.sqrtScalar(operand_value, ty, pt),
            .sin => Value.sinScalar(operand_value, ty, pt),
            .cos => Value.cosScalar(operand_value, ty, pt),
            .tan => Value.tanScalar(operand_value, ty, pt),
            .exp => Value.expScalar(operand_value, ty, pt),
            .exp2 => Value.exp2Scalar(operand_value, ty, pt),
            .log => Value.logScalar(operand_value, ty, pt),
            .log2 => Value.log2Scalar(operand_value, ty, pt),
            .log10 => Value.log10Scalar(operand_value, ty, pt),
            .floor => Value.floorScalar(operand_value, ty, pt),
            .ceil => Value.ceilScalar(operand_value, ty, pt),
            .round => Value.roundScalar(operand_value, ty, pt),
            .trunc_float => Value.truncScalar(operand_value, ty, pt),
            else => @compileError("not a unary instruction"),
        };
    }

    /// `@mulAdd`, element by element for a vector (see `Value.mulAddScalar`). An undefined operand
    /// gives an undefined result.
    fn mulAdd(self: *Interpreter, pt: PerThread, ty: Type, mulend1: Value, mulend2: Value, addend: Value) Error!Value {
        const zcu = pt.zcu;
        if (ty.zigTypeTag(zcu) != .vector) return mulAddScalar(pt, ty, mulend1, mulend2, addend);
        const elems = try self.arena.allocator().alloc(Index, ty.vectorLen(zcu));
        for (elems, 0..) |*elem, index| {
            const mulend1_elem = try mulend1.elemValue(pt, index);
            const mulend2_elem = try mulend2.elemValue(pt, index);
            const addend_elem = try addend.elemValue(pt, index);
            elem.* = (try mulAddScalar(pt, ty.childType(zcu), mulend1_elem, mulend2_elem, addend_elem)).toIntern();
        }
        return pt.aggregateValue(ty, elems);
    }

    fn mulAddScalar(pt: PerThread, ty: Type, mulend1: Value, mulend2: Value, addend: Value) Error!Value {
        const zcu = pt.zcu;
        if (mulend1.isUndef(zcu) or mulend2.isUndef(zcu) or addend.isUndef(zcu)) return pt.undefValue(ty);
        return Value.mulAddScalar(ty, mulend1, mulend2, addend, pt);
    }

    /// The integer a float truncates to, element by element for a vector, as
    /// `Sema.intFromFloatScalar` folds `@intFromFloat`. A NaN, an infinity, or a value outside the
    /// integer's range panics for a `*_safe` instruction and is illegal behavior otherwise.
    fn intFromFloat(self: *Interpreter, pt: PerThread, operand_value: Value, dest_ty: Type, comptime tag: Air.Inst.Tag) Error!Value {
        const zcu = pt.zcu;
        if (dest_ty.zigTypeTag(zcu) != .vector) return self.intFromFloatScalar(pt, operand_value, dest_ty, tag);
        const elems = try self.arena.allocator().alloc(Index, dest_ty.vectorLen(zcu));
        for (elems, 0..) |*elem, index| {
            const operand_elem = try operand_value.elemValue(pt, index);
            elem.* = (try self.intFromFloatScalar(pt, operand_elem, dest_ty.childType(zcu), tag)).toIntern();
        }
        return pt.aggregateValue(dest_ty, elems);
    }

    fn intFromFloatScalar(self: *Interpreter, pt: PerThread, operand_value: Value, int_ty: Type, comptime tag: Air.Inst.Tag) Error!Value {
        const zcu = pt.zcu;
        if (operand_value.isUndef(zcu)) return pt.undefValue(int_ty);

        const float = operand_value.toFloat(f128, zcu);
        const in_bounds = in_bounds: {
            if (std.math.isNan(float) or std.math.isInf(float)) break :in_bounds null;
            var big_int: std.math.big.int.Mutable = .{
                .limbs = try self.arena.allocator().alloc(std.math.big.Limb, std.math.big.int.calcLimbLen(float)),
                .len = undefined,
                .positive = undefined,
            };
            _ = big_int.setFloat(float, .trunc);
            const info = int_ty.intInfo(zcu);
            if (!big_int.toConst().fitsInTwosComp(info.signedness, info.bits)) break :in_bounds null;
            break :in_bounds big_int.toConst();
        };
        if (in_bounds) |big_int| return pt.intValue_big(int_ty, big_int);
        return switch (tag) {
            .int_from_float_safe, .int_from_float_optimized_safe => try self.safetyPanic(pt, .integer_part_out_of_bounds),
            .int_from_float, .int_from_float_optimized => error.IllegalBehavior,
            else => @compileError("not an int-from-float instruction"),
        };
    }

    /// The float an integer converts to, element by element for a vector, as `Sema.zirFloatFromInt`
    /// folds `@floatFromInt`.
    fn floatFromInt(self: *Interpreter, pt: PerThread, operand_value: Value, dest_ty: Type) Error!Value {
        const zcu = pt.zcu;
        if (dest_ty.zigTypeTag(zcu) != .vector) return floatFromIntScalar(pt, operand_value, dest_ty);
        const elems = try self.arena.allocator().alloc(Index, dest_ty.vectorLen(zcu));
        for (elems, 0..) |*elem, index| {
            const operand_elem = try operand_value.elemValue(pt, index);
            elem.* = (try floatFromIntScalar(pt, operand_elem, dest_ty.childType(zcu))).toIntern();
        }
        return pt.aggregateValue(dest_ty, elems);
    }

    fn floatFromIntScalar(pt: PerThread, operand_value: Value, float_ty: Type) Error!Value {
        if (operand_value.isUndef(pt.zcu)) return pt.undefValue(float_ty);
        return pt.floatValue(float_ty, operand_value.toFloat(f128, pt.zcu));
    }

    /// The integer an error's name maps to, as `Sema.zirIntFromError` folds `@intFromError`.
    fn intFromError(pt: PerThread, operand_value: Value, int_ty: Type) Error!Value {
        const zcu = pt.zcu;
        if (operand_value.isUndef(zcu)) return pt.undefValue(int_ty);
        const err_name = zcu.intern_pool.indexToKey(operand_value.toIntern()).err.name;
        return pt.intValue(int_ty, try pt.getErrorValue(err_name));
    }

    /// The name of an enum tag, as `Sema.zirTagName` folds `@tagName` (see `nameSlice`). A tag
    /// without a name is illegal behavior.
    fn tagName(self: *Interpreter, pt: PerThread, operand_value: Value, slice_ty: Type) Error!Value {
        const zcu = pt.zcu;
        if (operand_value.isUndef(zcu)) return pt.undefValue(slice_ty);
        const enum_ty = operand_value.typeOf(zcu);
        const field_index = enum_ty.enumTagFieldIndex(operand_value, zcu) orelse return error.IllegalBehavior;
        return self.nameSlice(pt, enum_ty.enumFieldName(field_index, zcu), slice_ty);
    }

    /// The name of an error, as `Sema.zirErrorName` folds `@errorName` (see `nameSlice`).
    fn errorName(self: *Interpreter, pt: PerThread, operand_value: Value, slice_ty: Type) Error!Value {
        const zcu = pt.zcu;
        if (operand_value.isUndef(zcu)) return pt.undefValue(slice_ty);
        return self.nameSlice(pt, zcu.intern_pool.indexToKey(operand_value.toIntern()).err.name, slice_ty);
    }

    /// `name` as a string literal (see `Sema.addStrLit`) sliced to the `[:0]const u8` a name
    /// builtin gives.
    fn nameSlice(self: *Interpreter, pt: PerThread, name: compiler.InternPool.NullTerminatedString, slice_ty: Type) Error!Value {
        const zcu = pt.zcu;
        const len = name.length(&zcu.intern_pool);
        const array_ptr: Value = .fromInterned((try self.line.?.sema.addStrLit(name.toString(), len)).toInterned().?);
        return .fromInterned(try pt.intern(.{ .slice = .{
            .ty = slice_ty.toIntern(),
            .ptr = (try pt.getCoerced(array_ptr, slice_ty.slicePtrFieldType(zcu))).toIntern(),
            .len = (try pt.intValue(.fromInterned(.usize_type), len)).toIntern(),
        } }));
    }

    /// The error an integer names, as `Sema.zirErrorFromInt` folds `@errorFromInt`. An integer
    /// that names no error is illegal behavior; runtime safety checks it with `cmp_lte_errors_len`
    /// before this instruction.
    fn errorFromInt(pt: PerThread, operand_value: Value, error_ty: Type) Error!Value {
        if (operand_value.isUndef(pt.zcu)) return pt.undefValue(error_ty);
        const name = layout.errorName(pt, operand_value.toUnsignedInt(pt.zcu)) orelse return error.IllegalBehavior;
        return .fromInterned(try pt.intern(.{ .err = .{ .ty = error_ty.toIntern(), .name = name } }));
    }

    /// The value `@atomicRmw` stores, as `Sema.zirAtomicRmw` folds it: what `op` makes of the stored
    /// value and `operand`.
    fn atomicRmw(self: *Interpreter, pt: PerThread, elem_ty: Type, stored: Value, operand_value: Value, op: std.lang.AtomicRmwOp) Error!Value {
        const zcu = pt.zcu;
        const sema = &self.line.?.sema;
        return switch (op) {
            .Xchg => operand_value,
            .Add => try arith.addMaybeWrap(sema, elem_ty, stored, operand_value),
            .Sub => try arith.subMaybeWrap(sema, elem_ty, stored, operand_value),
            .And => try arith.bitwiseBin(sema, elem_ty, stored, operand_value, .@"and"),
            .Nand => try arith.bitwiseBin(sema, elem_ty, stored, operand_value, .nand),
            .Or => try arith.bitwiseBin(sema, elem_ty, stored, operand_value, .@"or"),
            .Xor => try arith.bitwiseBin(sema, elem_ty, stored, operand_value, .xor),
            .Max => Value.numberMax(stored, operand_value, zcu),
            .Min => Value.numberMin(stored, operand_value, zcu),
        };
    }

    /// `@reduce` as `Sema.zirReduce` folds it: the elements combined in order, integer sums and
    /// products wrapping.
    fn reduce(self: *Interpreter, pt: PerThread, operand_value: Value, operand_ty: Type, op: std.lang.ReduceOp) Error!Value {
        const zcu = pt.zcu;
        const sema = &self.line.?.sema;
        const scalar_ty = operand_ty.childType(zcu);
        if (operand_value.isUndef(zcu)) return pt.undefValue(scalar_ty);

        var accum = try operand_value.elemValue(pt, 0);
        for (1..operand_ty.vectorLen(zcu)) |index| {
            const elem = try operand_value.elemValue(pt, index);
            accum = switch (op) {
                .And => try arith.bitwiseBin(sema, scalar_ty, accum, elem, .@"and"),
                .Or => try arith.bitwiseBin(sema, scalar_ty, accum, elem, .@"or"),
                .Xor => try arith.bitwiseBin(sema, scalar_ty, accum, elem, .xor),
                .Min => Value.numberMin(accum, elem, zcu),
                .Max => Value.numberMax(accum, elem, zcu),
                .Add => try arith.addMaybeWrap(sema, scalar_ty, accum, elem),
                .Mul => try arith.mulMaybeWrap(sema, scalar_ty, accum, elem),
            };
        }
        return accum;
    }

    /// The body of the case `operand_value` selects in a `switch_br` or `loop_switch_br`: the first
    /// case with an item equal to it or a range holding it, or the else body. Switching on an
    /// undefined operand is illegal behavior.
    fn switchCase(self: *Interpreter, pt: PerThread, air: *const Air, sw: Air.UnwrappedSwitch, operand_value: Value, frame: []const Bytes) Error![]const Air.Inst.Index {
        const zcu = pt.zcu;
        if (operand_value.isUndef(zcu)) return error.IllegalBehavior;
        var it = sw.iterateCases();
        while (it.next()) |case| {
            for (case.items) |item| {
                if ((try self.scalar(pt, air, item, frame)).toIntern() == operand_value.toIntern()) return case.body;
            }
            for (case.ranges) |range| {
                const low = try self.scalar(pt, air, range[0], frame);
                const high = try self.scalar(pt, air, range[1], frame);
                if (operand_value.order(low, zcu).compare(.gte) and operand_value.order(high, zcu).compare(.lte)) return case.body;
            }
        }
        return it.elseBody();
    }

    /// Runs the panic function Sema prepared for a failed safety check, as a backend calls it where an
    /// instruction carries its own check (see `Air.Legalize`). The function doesn't return: its trap
    /// stops the run.
    fn safetyPanic(self: *Interpreter, pt: PerThread, id: compiler.Zcu.SimplePanicId) Error!noreturn {
        const zcu = pt.zcu;
        const func = zcu.intern_pool.unwrapCoercedFunc(zcu.std_lang_decl_values.get(id.toStdLangDecl()));
        _ = try self.runFunc(pt, func, &.{});
        return error.MalformedAir;
    }

    /// An integer as a value of a destination integer or enum type, element by element for a vector,
    /// as `@intCast` and `@enumFromInt` fold. A value outside the destination's range, or one an
    /// exhaustive enum doesn't name, panics for `int_cast_safe` (see
    /// `Air.Legalize.safeIntcastBlockPayload`) and is illegal behavior for `int_cast`.
    fn intCast(self: *Interpreter, pt: PerThread, val: Value, dest_ty: Type, comptime tag: Air.Inst.Tag) Error!Value {
        const zcu = pt.zcu;
        if (dest_ty.zigTypeTag(zcu) != .vector) return self.intCastScalar(pt, val, dest_ty, tag);
        const elems = try self.arena.allocator().alloc(Index, dest_ty.vectorLen(zcu));
        for (elems, 0..) |*elem, index| {
            const val_elem = try val.elemValue(pt, index);
            elem.* = (try self.intCastScalar(pt, val_elem, dest_ty.childType(zcu), tag)).toIntern();
        }
        return pt.aggregateValue(dest_ty, elems);
    }

    fn intCastScalar(self: *Interpreter, pt: PerThread, val: Value, dest_ty: Type, comptime tag: Air.Inst.Tag) Error!Value {
        const zcu = pt.zcu;
        if (val.isUndef(zcu)) return pt.undefValue(dest_ty);

        const is_enum = dest_ty.zigTypeTag(zcu) == .@"enum";
        const int_ty = if (is_enum) dest_ty.backingIntType(zcu) else dest_ty;
        const info = int_ty.intInfo(zcu);
        var space: Value.BigIntSpace = undefined;
        const big_int = val.toBigInt(&space, zcu);
        const result: ?Value = result: {
            if (!big_int.fitsInTwosComp(info.signedness, info.bits)) break :result null;
            const int_val = try pt.intValue_big(int_ty, big_int);
            if (!is_enum) break :result int_val;
            const enum_val = try pt.enumValue(dest_ty, int_val);
            if (!hasEnumName(pt, enum_val)) break :result null;
            break :result enum_val;
        };
        if (result) |value| return value;
        return switch (tag) {
            .int_cast_safe => try self.safetyPanic(pt, if (is_enum) .invalid_enum_value else .integer_out_of_bounds),
            .int_cast => error.IllegalBehavior,
            else => @compileError("not an integer cast instruction"),
        };
    }

    /// Compares two operands of type `ty`, element by element for vectors (see `compareScalar`).
    fn compare(self: *Interpreter, pt: PerThread, lhs: Value, rhs: Value, ty: Type, op: std.math.CompareOperator) Error!Value {
        const zcu = pt.zcu;
        if (ty.zigTypeTag(zcu) != .vector) return compareScalar(pt, lhs, rhs, ty, op);
        const elems = try self.arena.allocator().alloc(Index, ty.vectorLen(zcu));
        for (elems, 0..) |*elem, index| {
            const lhs_elem = try lhs.elemValue(pt, index);
            const rhs_elem = try rhs.elemValue(pt, index);
            elem.* = (try compareScalar(pt, lhs_elem, rhs_elem, ty.childType(zcu), op)).toIntern();
        }
        const bool_vector_ty = try pt.vectorType(.{ .len = ty.vectorLen(zcu), .child = .bool_type });
        return pt.aggregateValue(bool_vector_ty, elems);
    }

    /// Compares two scalars as `Sema.compareScalar` does: floats in IEEE order, so signed zeros are
    /// equal and NaN compares unordered, and other values by equality or order. An undefined
    /// operand gives an undefined result, as `Sema.cmpSelf` folds it.
    fn compareScalar(pt: PerThread, lhs: Value, rhs: Value, ty: Type, op: std.math.CompareOperator) Error!Value {
        const zcu = pt.zcu;
        if (lhs.isUndef(zcu) or rhs.isUndef(zcu)) return .undef_bool;
        const coerced_lhs = try pt.getCoerced(lhs, ty);
        const coerced_rhs = try pt.getCoerced(rhs, ty);
        if (coerced_lhs.isFloat(zcu) or coerced_rhs.isFloat(zcu)) {
            return .makeBool(Value.compareHetero(coerced_lhs, op, coerced_rhs, zcu));
        }
        return .makeBool(switch (op) {
            .eq => Value.eql(coerced_lhs, coerced_rhs, ty, zcu),
            .neq => !Value.eql(coerced_lhs, coerced_rhs, ty, zcu),
            else => Value.compareHetero(coerced_lhs, op, coerced_rhs, zcu),
        });
    }
};

/// Whether `val` is a value its type can hold by name: every value but the unnamed tags of an
/// exhaustive enum, which `is_named_enum_value` reports.
fn hasEnumName(pt: PerThread, val: Value) bool {
    const zcu = pt.zcu;
    const ty = val.typeOf(zcu);
    if (ty.zigTypeTag(zcu) != .@"enum" or ty.isNonexhaustiveEnum(zcu)) return true;
    return ty.enumTagFieldIndex(val, zcu) != null;
}

/// Whether an optional is null, or null when that is undefined. A pointer-like optional is null
/// when its bytes are zero; any other, when its flag byte is (see `codegen.generateSymbol`).
fn optionalIsNull(pt: PerThread, optional_ty: Type, optional: Bytes) ?bool {
    const zcu = pt.zcu;
    if (optional_ty.optionalReprIsPayload(zcu)) {
        if (!optional.isDefined(0, optional.data.len)) return null;
        return std.mem.allEqual(u8, optional.data, 0);
    }
    const flag_offset = optional_ty.optionalChild(zcu).abiSize(zcu);
    if (!optional.isDefined(flag_offset, 1)) return null;
    return optional.data[@intCast(flag_offset)] == 0;
}

/// Whether two runs of bytes hold the same defined bits.
fn bytesEqual(a: Bytes, b: Bytes) bool {
    if (a.data.len != b.data.len) return false;
    if (!a.isDefined(0, a.data.len) or !b.isDefined(0, b.data.len)) return false;
    return std.mem.eql(u8, a.data, b.data);
}

fn offsetPointer(ptr: Pointer, offset: u64) Pointer {
    return .{ .allocation = ptr.allocation, .address = ptr.address +% offset };
}

/// `ptr` moved back by `offset`. An address below zero is illegal behavior.
fn retreatPointer(ptr: Pointer, offset: u64) Error!Pointer {
    if (offset > ptr.address) return error.IllegalBehavior;
    return .{ .allocation = ptr.allocation, .address = ptr.address - offset };
}
