//! A tree-walking interpreter over the real compiler's `Air`. The frontend analyzes a runtime body
//! to `Air` and `air_capture_hook` hands it here; `run` walks the main block, and the Zig callees
//! it reaches through the captured-body map. Running on the runtime plane gives side effects, which
//! reach the operating system the interpreter presents (see `os`).
//!
//! A call doesn't recurse on the interpreter's own stack: each running call stores its frame and
//! the bodies it is inside in the run's arena, and one loop steps the innermost (see `runFunc`).
//! The program's stack, whose size the target sets, bounds how deep calls nest, as it bounds
//! compiled code's.
//!
//! Every value is bytes, laid out as the target lays it out (see `layout`), and memory is the
//! interpreter's own (see `Memory`): pointers carry the allocation they point into, and every
//! access is checked against that allocation. Arithmetic, comparison and conversion read their
//! operands back as compiler values and compute through the compiler's own folds.

const std = @import("std");
const compiler = @import("compiler");
const lowering = @import("lowering.zig");
const layout = @import("interp/layout.zig");
const arch = @import("interp/arch.zig");
const os = @import("interp/os.zig");
const Memory = @import("interp/Memory.zig");
const Body = @import("interp/Body.zig");
const debug = @import("interp/debug.zig");

const arith = compiler.arith;
const Air = compiler.Air;
const Value = compiler.Value;
const Type = compiler.Type;
const Index = compiler.InternPool.Index;
const PerThread = compiler.Zcu.PerThread;
const Bytes = Memory.Bytes;
const Pointer = Memory.Pointer;
const assert = std.debug.assert;

/// The interpreter the capture hook feeds. A session points this at its own instance before
/// analysis.
pub var active: ?*Interpreter = null;

/// How many return addresses an error return trace has room for, as `Sema.setupErrorReturnTrace`
/// sizes the trace of a function that starts its own.
const error_return_trace_address_count = 32;

/// Named so the walk's mutually recursive helpers, such as a safety check's panic call
/// (`safetyPanic` -> `runFunc`), have a fixed set: an inferred set can't close a cycle.
pub const Error = compiler.Zcu.CompileError || os.Error || error{
    AnalysisFail,
    BodyNotCaptured,
    CalleeNotCallable,
    MalformedAir,
    /// A result reaches a local whose final value points back into itself, which can't be the
    /// value of an anon decl (see `Sema.zirMakePtrConst`).
    SelfReferentialLocal,
    /// An instruction ran on operands outside its contract, such as a zero divisor, a shift amount
    /// as wide as its operand, an access outside an allocation or through a freed one, or
    /// `unreachable` reached. Runtime safety checks most of these with separate instructions, so
    /// this happens where safety is off, and the language defines no result.
    IllegalBehavior,
};

/// Why the innermost running body stopped: a value to the function's caller, a branch to an
/// enclosing block carrying that block's result, a jump back to the start of an enclosing loop, a
/// dispatch back to an enclosing `loop_switch_br` carrying its next operand, a call to a Zig
/// function, a nested body to enter, or the body a noreturn branch continues with in place of the
/// rest of the running one (see `runFunc`).
const Flow = union(enum) {
    @"return": Bytes,
    br: struct { block: Air.Inst.Index, value: Bytes },
    repeat: Air.Inst.Index,
    dispatch: struct { block: Air.Inst.Index, value: Bytes },
    call: struct { func: Index, args: []const Bytes },
    enter: RunningBody,
    branch: []const Air.Inst.Index,
};

/// A body a call is inside, and the position of its next instruction. Entries nest as the bodies
/// do, the call's main body first; a branch, repeat or dispatch names the instruction that opened
/// the entry it leaves.
const RunningBody = struct {
    kind: union(enum) {
        main,
        block: Air.Inst.Index,
        loop: Air.Inst.Index,
        loop_switch: Air.Inst.Index,
    },
    body: []const Air.Inst.Index,
    position: u32 = 0,
};

/// Installs the body-capture hook, and the explorer's codegen hooks, which record only while a
/// lowering is active (see `lowering.active`). The hooks are process-global, so they are set once.
pub fn register() void {
    compiler.Zcu.PerThread.air_capture_hook = &capture;
    compiler.Zcu.PerThread.codegen_capture_hook = &lowering.generated;
    compiler.codegen.mir_origin_hook = lowering.mir_origin_hook;
    compiler.backends.x86_64.CodeGen.add_inst_hook = &lowering.x86_64.addedInst;
}

/// Takes a body the session's compilation analyzes. That compilation doesn't emit a binary, so the
/// interpreter is the body's only consumer. Any other compilation in the process (a codegen
/// compile) emits a binary, and its backend takes the body the hook leaves, on its own codegen task
/// (see `Zcu.Feature.separate_thread`); the explorer's lowering reads it first (see `lowering`).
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
    // ? The compilation allocates the body and its liveness, and the interpreter frees them.
    std.debug.assert(self.gpa.ptr == pt.zcu.gpa.ptr and self.gpa.vtable == pt.zcu.gpa.vtable);

    // ? The compiler owns `air` until the hook returns, and frees it when the hook fails (see
    // `Zcu.PerThread.analyzeFuncBody`).
    var liveness = try Air.Liveness.analyze(pt.zcu, air, ip);
    errdefer liveness.deinit(self.gpa);
    const origins = try self.gpa.dupe(compiler.Sema.AirOrigin, air_origins);
    errdefer self.gpa.free(origins);

    const gop = try self.bodies.getOrPut(self.gpa, func);
    if (gop.found_existing) gop.value_ptr.deinit(self.gpa);
    gop.value_ptr.* = .{ .air = air, .liveness = liveness, .air_origins = origins };
    // ? A function's code spans its instructions (see `layout.namedAllocation`), so a body of a
    // new length takes new code; pointers to the old code still call the function.
    _ = self.memory.named.remove(.{ .function = func });
}

pub const Interpreter = struct {
    gpa: std.mem.Allocator,
    /// Holds the values a run computes, released when the next run starts.
    arena: std.heap.ArenaAllocator,
    bodies: Body.Map,
    /// The compilation whose bodies the interpreter runs, set by the session before its first
    /// analysis.
    zcu: ?*compiler.Zcu = null,
    /// The session's memory: globals and constants last for the session, and a function's locals
    /// until it returns.
    memory: Memory,
    /// The process the program runs as, which the session points at its output.
    process: os.Process = .{},
    /// The program's stack, made by the first run (see `stack_bytes`).
    stack: ?Memory.Allocation.Id = null,
    /// The running line's state, set while `run` is on the stack.
    line: ?*Line = null,
    /// The prelude's generic `capture`, which the session sets once the prelude is analyzed. A call
    /// to one of its instances doesn't run a body: it stores its argument as `captured`.
    capture_func: Index = .none,
    /// The value the last run passed to `capture_func`, null when it didn't pass one.
    captured: ?Value = null,

    /// What a running line stores across its calls.
    const Line = struct {
        /// A placeholder `Sema` and `Block` for the compiler's comptime primitives (see `arith`),
        /// which take them for their allocator and per-thread handle.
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
        /// The innermost running call, null before the first starts.
        call: ?*Call = null,
        /// The lowest address of the stack in use: the innermost call's frame record, or the top of
        /// the stack before the first call (see `pushFrame`).
        stack_pointer: u64,
    };

    /// One running call.
    const Call = struct {
        func: Index,
        air: *const Air,
        liveness: *const Air.Liveness,
        frame: []Bytes,
        args: []const Bytes,
        /// How many of `args` the body's `arg` instructions have taken.
        args_taken: u32 = 0,
        /// The bodies the call is inside, innermost last.
        bodies: std.ArrayList(RunningBody) = .empty,
        /// The caller's error return trace, which the line's is reset to when the call returns.
        caller_err_return_trace: ?Pointer,
        /// The locals the call's `alloc`s made, freed when it returns.
        locals: std.ArrayList(Memory.Allocation.Id) = .empty,
        /// The call that made this one, null for the first.
        caller: ?*Call,
        /// The instruction running, which a call it makes returns to (see `codeAddress`).
        inst: Air.Inst.Index,
        /// Where the caller's code resumes when this call returns, or 0 for the first call, which
        /// the interpreter makes (see `@returnAddress`).
        return_address: u64,
        /// The address of the call's frame record on the stack (see `pushFrame` and
        /// `@frameAddress`).
        frame_address: u64,
    };

    /// The size of the program's stack, the size the linkers give a program's stack by default on
    /// the targets a session runs on (see `link.Elf`, `link.Lld` and `link.Wasm`). Past it a call
    /// overflows the stack, which ends the process as the operating system ends one (see
    /// `os.fault`).
    const stack_bytes: u64 = 16 * 1024 * 1024;

    pub fn init(gpa: std.mem.Allocator) Interpreter {
        var interpreter: Interpreter = .{
            .gpa = gpa,
            .arena = .init(gpa),
            .bodies = .empty,
            .memory = .init(gpa),
        };
        interpreter.process.reset();
        return interpreter;
    }

    pub fn deinit(self: *Interpreter) void {
        var it = self.bodies.valueIterator();
        while (it.next()) |body| body.deinit(self.gpa);
        self.bodies.deinit(self.gpa);
        self.memory.deinit();
        self.process.deinit(self.gpa);
        self.arena.deinit();
    }

    /// Forgets what earlier runs left behind: every global's value, every allocation and every
    /// open file. The captured bodies stay: the compiler analyzes an unchanged function once and
    /// captures its body only then, so a function declared again after a reset runs on the body
    /// captured before it.
    pub fn reset(self: *Interpreter) void {
        self.memory.reset();
        self.stack = null;
        self.process.reset();
    }

    fn context(self: *Interpreter, pt: PerThread) layout.Context {
        return .{
            .pt = pt,
            .memory = &self.memory,
            .arena = self.arena.allocator(),
            .bodies = &self.bodies,
        };
    }

    /// Interprets the captured body of `func`, the top of a call tree, and reads its result back as
    /// a compiler value (see `layout.read`). Values the run computes live in the arena, released
    /// when the next run starts. A run that fails puts back every global it wrote.
    pub fn run(self: *Interpreter, pt: PerThread, func: Index, args: []const Value) Error!Value {
        _ = self.arena.reset(.retain_capacity);
        self.captured = null;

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
            .stack_pointer = undefined,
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
        self.process.startRun();
        defer self.process.endRun(succeeded);
        self.memory.startRun();
        defer self.memory.endRun(succeeded);
        defer for (line.line_locals.items) |id| self.memory.free(id);

        const stack = self.memory.get(try self.stackAllocation(pt)).*;
        line.stack_pointer = stack.address + stack.size;

        if (zcu.comp.config.any_error_tracing and ip.funcAnalysisUnordered(func).has_error_trace) {
            line.err_return_trace = try self.startErrorReturnTrace(pt);
        }
        const arg_bytes = try self.arena.allocator().alloc(Bytes, args.len);
        for (args, arg_bytes) |arg, *bytes| bytes.* = try layout.encode(self.context(pt), arg);
        const result = try self.runFunc(pt, func, arg_bytes);

        var promoted: layout.Promoted = .empty;
        const return_ty: Type = .fromInterned(fn_ty_info.return_type);
        const value = try layout.read(self.context(pt), &promoted, return_ty, result, 0);
        succeeded = true;
        return value;
    }

    /// The error return trace a run's first function records into. That function has the default
    /// calling convention, so it receives its trace from its caller, the interpreter; the trace is
    /// built as `Sema.setupErrorReturnTrace` builds one for a function that starts its own: room
    /// for `error_return_trace_address_count` return addresses and an index of 0. Returns null when
    /// the analysis never resolved `std.lang.StackTrace`, since no code then reads a trace.
    fn startErrorReturnTrace(self: *Interpreter, pt: PerThread) Error!?Pointer {
        const zcu = pt.zcu;
        const ip = &zcu.intern_pool;
        const arena = self.arena.allocator();
        const stack_trace_index = zcu.std_lang_decl_values.get(.StackTrace);
        if (stack_trace_index == .none) return null;
        const stack_trace_ty: Type = .fromInterned(stack_trace_index);
        const line = self.line.?;

        const address_count = error_return_trace_address_count;
        const addresses_ty = try pt.arrayType(.{ .len = address_count, .child = .usize_type });
        const addresses = try self.memory.allocate(
            .{ .local = addresses_ty },
            addresses_ty.abiSize(zcu),
            addresses_ty.abiAlignment(zcu),
        );
        try line.line_locals.append(arena, addresses);
        const trace = try self.memory.allocate(
            .{ .local = stack_trace_ty },
            stack_trace_ty.abiSize(zcu),
            stack_trace_ty.abiAlignment(zcu),
        );
        try line.line_locals.append(arena, trace);

        const struct_type = ip.loadStructType(stack_trace_index);
        const index_name =
            try ip.getOrPutString(zcu.gpa, zcu.comp.io, pt.tid, "index", .no_embedded_nulls);
        const addresses_name = try ip.getOrPutString(
            zcu.gpa,
            zcu.comp.io,
            pt.tid,
            "instruction_addresses",
            .no_embedded_nulls,
        );
        const index_field = struct_type.nameIndex(ip, index_name) orelse return error.MalformedAir;
        const addresses_field =
            struct_type.nameIndex(ip, addresses_name) orelse return error.MalformedAir;

        const trace_address = self.memory.get(trace).address;
        const trace_pointer: Pointer = .{ .allocation = trace, .address = trace_address };
        const addresses_address = self.memory.get(addresses).address;
        const addresses_pointer: Pointer =
            .{ .allocation = addresses, .address = addresses_address };
        const usize_ty: Type = .fromInterned(.usize_type);
        const word_size = layout.pointerSize(zcu);
        var slice = try self.zeroBytes(2 * word_size);
        try layout.writePointer(self.context(pt), arena, &slice, 0, addresses_pointer);
        const len = try pt.intValue(usize_ty, address_count);
        try layout.write(self.context(pt), arena, &slice, word_size, len);
        const addresses_offset = stack_trace_ty.structFieldOffset(addresses_field, zcu);
        try self.memory.store(offsetPointer(trace_pointer, addresses_offset), slice);
        const index_offset = stack_trace_ty.structFieldOffset(index_field, zcu);
        const index = try self.encode(pt, try pt.intValue(usize_ty, 0));
        try self.memory.store(offsetPointer(trace_pointer, index_offset), index);
        return trace_pointer;
    }

    /// Runs `func` as a call the innermost running call makes, at the instruction it is running,
    /// or as the first call when none is running, and returns its result. The calls it makes run
    /// in the same loop: a call stops its caller's body, and its return stores the result as the
    /// caller's call instruction's and resumes the caller after it.
    fn runFunc(self: *Interpreter, pt: PerThread, func: Index, args: []const Bytes) Error!Bytes {
        const line = self.line.?;
        const depth_base = line.depth;
        errdefer while (line.depth > depth_base) self.leaveCall(pt);

        try self.enterCall(pt, func, args);
        while (true) {
            const call = line.call.?;
            switch (try self.runBody(pt, call)) {
                .call => |callee| try self.enterCall(pt, callee.func, callee.args),
                .enter => |running_body| {
                    try call.bodies.append(self.arena.allocator(), running_body);
                },
                .branch => |body| {
                    const innermost = &call.bodies.items[call.bodies.items.len - 1];
                    innermost.body = body;
                    innermost.position = 0;
                },
                .br => |br| {
                    const target = try bodyOpenedBy(call, br.block);
                    switch (target.kind) {
                        .block, .loop => {},
                        .main, .loop_switch => return error.MalformedAir,
                    }
                    call.frame[@backingInt(br.block)] = br.value;
                    _ = call.bodies.pop();
                },
                .repeat => |loop_inst| {
                    const target = try bodyOpenedBy(call, loop_inst);
                    if (target.kind != .loop) return error.MalformedAir;
                    // ? A noreturn branch may have replaced the loop's body (see `Flow`).
                    target.body = call.air.unwrapBlock(loop_inst).body;
                    target.position = 0;
                },
                .dispatch => |dispatch| {
                    const target = try bodyOpenedBy(call, dispatch.block);
                    if (target.kind != .loop_switch) return error.MalformedAir;
                    const sw = call.air.unwrapSwitch(dispatch.block);
                    const operand_ty = call.air.typeOf(sw.operand, &pt.zcu.intern_pool);
                    const operand =
                        try layout.readScalar(self.context(pt), operand_ty, dispatch.value, 0);
                    target.body = try self.switchCase(pt, call.air, sw, operand, call.frame);
                    target.position = 0;
                },
                .@"return" => |value| {
                    // ? The first function's locals stay until its result is read back (see
                    // `run`), so they move to the line's.
                    if (line.depth == 1) {
                        try line.line_locals.appendSlice(self.arena.allocator(), call.locals.items);
                        call.locals.clearRetainingCapacity();
                    }
                    self.leaveCall(pt);
                    if (line.depth == depth_base) return value;
                    const caller = line.call.?;
                    caller.frame[@backingInt(caller.inst)] = value;
                },
            }
        }
    }

    /// Starts `func` as a call the innermost running call makes, at the instruction it is running,
    /// or as the first call when none is running, and makes it the innermost.
    fn enterCall(self: *Interpreter, pt: PerThread, func: Index, args: []const Bytes) Error!void {
        const body = self.bodies.getPtr(func) orelse return error.BodyNotCaptured;
        const air = &body.air;
        const line = self.line.?;
        const arena = self.arena.allocator();

        // ? A return address is the address of the instruction after the call, as a backend's
        // call instruction pushes it; a stack trace subtracts one to name the call.
        const return_address: u64 = if (line.call) |caller| address: {
            if (!arch.current.has_return_address) break :address 0;
            break :address try self.codeAddress(pt, caller.func, caller.inst) + 1;
        } else 0;
        const call = try arena.create(Call);
        call.* = .{
            .func = func,
            .air = air,
            .liveness = &body.liveness,
            .frame = try arena.alloc(Bytes, air.instructions.len),
            .args = args,
            .caller_err_return_trace = line.err_return_trace,
            .caller = line.call,
            .inst = undefined,
            .return_address = return_address,
            .frame_address = undefined,
        };
        try call.bodies.append(arena, .{ .kind = .main, .body = air.getMainBody() });
        call.frame_address = try self.pushFrame(pt, call);

        line.call = call;
        line.depth += 1;
    }

    /// Ends the innermost call: frees its locals, and gives the caller back its stack pointer and
    /// error return trace.
    fn leaveCall(self: *Interpreter, pt: PerThread) void {
        const line = self.line.?;
        const call = line.call.?;
        assert(line.depth > 0);

        for (call.locals.items) |id| self.memory.free(id);
        line.call = call.caller;
        line.stack_pointer = call.frame_address + frameRecordSize(pt);
        line.err_return_trace = call.caller_err_return_trace;
        line.depth -= 1;
    }

    /// Leaves the bodies `call` is inside within the one the instruction `inst` opened, and returns
    /// that body, now the innermost.
    fn bodyOpenedBy(call: *Call, inst: Air.Inst.Index) Error!*RunningBody {
        while (call.bodies.items.len > 0) {
            const innermost = &call.bodies.items[call.bodies.items.len - 1];
            const opener = switch (innermost.kind) {
                .main => return error.MalformedAir,
                .block, .loop, .loop_switch => |opener| opener,
            };
            if (opener == inst) return innermost;
            _ = call.bodies.pop();
        }
        return error.MalformedAir;
    }

    /// The program's stack, made on first use, aligned as the target's ABI aligns it.
    fn stackAllocation(self: *Interpreter, pt: PerThread) Error!Memory.Allocation.Id {
        if (self.stack) |id| return id;
        const target = pt.zcu.getTarget();
        const alignment: compiler.InternPool.Alignment = .fromByteUnits(target.stackAlignment());
        const id = try self.memory.allocate(.stack, stack_bytes, alignment);
        self.stack = id;
        return id;
    }

    /// The bytes of the frame record a call pushes (see `pushFrame`): two words, or 0 where calls
    /// don't push one (see `arch.Architecture.has_frame_record`).
    fn frameRecordSize(pt: PerThread) u64 {
        if (!arch.current.has_frame_record) return 0;
        return 2 * layout.pointerSize(pt.zcu);
    }

    /// Pushes `call`'s frame record below the caller's and returns its address, the call's frame
    /// address. The record stores the caller's frame address, 0 for the first call, and then the
    /// call's return address, as a frame pointer chain lays them out on the targets a session runs
    /// on (see `std.debug.StackIterator.fp_to_bp_offset` and `fp_to_ra_offset`). Where calls don't
    /// push a record, the frame address is the stack pointer at the call.
    fn pushFrame(self: *Interpreter, pt: PerThread, call: *const Call) Error!u64 {
        const line = self.line.?;
        if (!arch.current.has_frame_record) return line.stack_pointer;
        const word_size = layout.pointerSize(pt.zcu);
        const record_size = frameRecordSize(pt);
        const stack_id = try self.stackAllocation(pt);
        const stack_address = self.memory.get(stack_id).address;
        if (line.stack_pointer - stack_address < record_size) {
            return os.fault(self.osContext(), .stack_overflow);
        }

        const frame_address = line.stack_pointer - record_size;
        const caller_frame_address = if (call.caller) |caller| caller.frame_address else 0;
        const usize_ty: Type = .fromInterned(.usize_type);
        const record: Pointer = .{ .allocation = stack_id, .address = frame_address };
        try self.memory.store(record, (try self.wordBytes(pt, usize_ty, caller_frame_address)).?);
        const return_address_slot = offsetPointer(record, word_size);
        const return_address = (try self.wordBytes(pt, usize_ty, call.return_address)).?;
        try self.memory.store(return_address_slot, return_address);

        line.stack_pointer = frame_address;
        return frame_address;
    }

    /// The address of instruction `inst` of `func`'s code, which spans a byte per instruction (see
    /// `layout.namedAllocation`).
    fn codeAddress(self: *Interpreter, pt: PerThread, func: Index, inst: Air.Inst.Index) Error!u64 {
        const id = try layout.namedAllocation(self.context(pt), .{ .function = func });
        return self.memory.get(id).address + @backingInt(inst);
    }

    /// Runs `call`'s innermost body an instruction at a time from its position until an
    /// instruction stops it (see `Flow`), storing each instruction's result in the call's frame at
    /// the instruction's index. The position moves past each instruction as it starts, so the body
    /// resumes after an instruction that stopped it. Each instruction runs in a function of its
    /// own, as a backend generates each (see `codegen.c.genBodyInner`).
    fn runBody(self: *Interpreter, pt: PerThread, call: *Call) Error!Flow {
        const ip = &pt.zcu.intern_pool;
        const air = call.air;
        const liveness = call.liveness;
        const tags = air.instructions.items(.tag);
        const datas = air.instructions.items(.data);
        const frame = call.frame;
        const running = &call.bodies.items[call.bodies.items.len - 1];
        while (running.position < running.body.len) {
            const inst = running.body[running.position];
            running.position += 1;
            const data = datas[@backingInt(inst)];
            call.inst = inst;
            // * Sema rewrites the allocs and stores of a comptime-resolved local into dead
            // placeholders and leaves them to liveness, so this skips what a backend skips. An
            // unused `arg` still takes its argument's position.
            const unused = liveness.isUnused(inst) and !air.mustLower(inst, ip);
            if (unused and tags[@backingInt(inst)] != .arg) continue;

            frame[@backingInt(inst)] = switch (tags[@backingInt(inst)]) {
                .arg => arg: {
                    defer call.args_taken += 1;
                    break :arg call.args[call.args_taken];
                },
                .set_err_return_trace => {
                    self.line.?.err_return_trace = try self.pointer(pt, data.un_op, frame);
                    continue;
                },
                .err_return_trace => try self.airErrReturnTrace(pt, air, inst),
                .save_err_return_trace_index => try self.airSaveErrReturnTraceIndex(pt, air, inst),
                .call,
                .call_always_tail,
                .call_never_tail,
                .call_never_inline,
                => {
                    if (try self.airCall(pt, air, inst, frame)) |flow| return flow;
                    continue;
                },
                .alloc, .ret_ptr => try self.pointerBytes(pt, try self.allocate(pt, data.ty, call)),
                .store,
                .store_safe,
                .atomic_store_unordered,
                .atomic_store_monotonic,
                .atomic_store_release,
                .atomic_store_seq_cst,
                => {
                    try self.airStore(pt, air, inst, frame);
                    continue;
                },
                .load => try self.loadOperand(pt, air, data.ty_op.operand, frame),
                .ret_load => return .{
                    .@"return" = try self.loadOperand(pt, air, data.un_op, frame),
                },
                .struct_field_ptr => try self.airStructFieldPtr(pt, air, inst, frame),
                .struct_field_ptr_index_0,
                => try self.airStructFieldPtrIndex(pt, air, inst, frame, 0),
                .struct_field_ptr_index_1,
                => try self.airStructFieldPtrIndex(pt, air, inst, frame, 1),
                .struct_field_ptr_index_2,
                => try self.airStructFieldPtrIndex(pt, air, inst, frame, 2),
                .struct_field_ptr_index_3,
                => try self.airStructFieldPtrIndex(pt, air, inst, frame, 3),
                .field_parent_ptr => try self.airFieldParentPtr(pt, air, inst, frame),
                .agg_field_val => try self.airAggFieldVal(pt, air, inst, frame),
                .aggregate_init => try self.airAggregateInit(pt, air, inst, frame),
                .union_init => try self.airUnionInit(pt, air, inst, frame),
                .get_union_tag => try self.airGetUnionTag(pt, air, inst, frame),
                .set_union_tag => {
                    try self.airSetUnionTag(pt, air, inst, frame);
                    continue;
                },
                .ptr_cast, .error_cast => try self.operandBytes(pt, data.ty_op.operand, frame),
                .int_from_ptr => try self.airIntFromPtr(pt, air, inst, frame),
                .ret_addr => try self.airRetAddr(pt, air, inst, call),
                .frame_addr => try self.airFrameAddress(pt, air, inst, call),
                .ptr_from_int => try self.airPtrFromInt(pt, air, inst, frame),
                inline .bit_cast,
                .bit_cast_safe,
                => |tag| try self.airBitCast(pt, air, inst, frame, tag),
                inline .int_cast,
                .int_cast_safe,
                => |tag| try self.airIntCast(pt, air, inst, frame, tag),
                .fpext, .fptrunc => try self.airFloatCast(pt, air, inst, frame),
                .slice_ptr => try self.airSlicePtr(pt, air, inst, frame),
                .slice_len => try self.airSliceLen(pt, air, inst, frame),
                .ptr_slice_ptr_ptr => try self.airPtrSlicePtrPtr(pt, air, inst, frame),
                .ptr_slice_len_ptr => try self.airPtrSliceLenPtr(pt, air, inst, frame),
                .slice => try self.airSlice(pt, air, inst, frame),
                .memcpy, .memmove => {
                    try self.airMemcpy(pt, air, inst, frame);
                    continue;
                },
                .memset, .memset_safe => {
                    try self.airMemset(pt, air, inst, frame);
                    continue;
                },
                .slice_elem_val, .ptr_elem_val => try self.airPtrElemVal(pt, air, inst, frame),
                .array_elem_val => try self.airArrayElemVal(pt, air, inst, frame),
                .slice_elem_ptr, .ptr_elem_ptr => try self.airPtrElemPtr(pt, air, inst, frame),
                .array_to_slice => try self.airArrayToSlice(pt, air, inst, frame),
                .errunion_payload_ptr_set,
                => try self.airErrUnionPayloadPtrSet(pt, air, inst, frame),
                inline .is_err,
                .is_non_err,
                .is_err_ptr,
                .is_non_err_ptr,
                => |tag| try self.airIsErr(pt, air, inst, frame, tag),
                .@"try", .try_cold => {
                    if (try self.airTry(pt, air, inst, call)) |flow| return flow;
                    continue;
                },
                .try_ptr, .try_ptr_cold => {
                    if (try self.airTryPtr(pt, air, inst, call)) |flow| return flow;
                    continue;
                },
                .unwrap_errunion_payload => try self.airUnwrapErrUnionPayload(pt, air, inst, frame),
                inline .unwrap_errunion_err,
                .unwrap_errunion_err_ptr,
                => |tag| try self.airUnwrapErrUnionErr(pt, air, inst, frame, tag),
                .unwrap_errunion_payload_ptr,
                => try self.airUnwrapErrUnionPayloadPtr(pt, air, inst, frame),
                .wrap_errunion_payload => try self.airWrapErrUnionPayload(pt, air, inst, frame),
                .wrap_errunion_err => try self.airWrapErrUnionErr(pt, air, inst, frame),
                .optional_payload => try self.airOptionalPayload(pt, air, inst, frame),
                .optional_payload_ptr => try self.operandBytes(pt, data.ty_op.operand, frame),
                .wrap_optional => try self.airWrapOptional(pt, air, inst, frame),
                .optional_payload_ptr_set,
                => try self.airOptionalPayloadPtrSet(pt, air, inst, frame),
                inline .is_null,
                .is_non_null,
                .is_null_ptr,
                .is_non_null_ptr,
                => |tag| try self.airIsNull(pt, air, inst, frame, tag),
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
                => |tag| try self.encode(pt, try self.binary(pt, air, inst, frame, tag)),
                inline .add_with_overflow,
                .sub_with_overflow,
                .mul_with_overflow,
                .shl_with_overflow,
                => |tag| try self.encode(pt, try self.withOverflow(pt, air, inst, frame, tag)),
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
                => |tag| try self.encode(pt, try self.unary(pt, air, inst, frame, tag)),
                .mul_add => try self.airMulAdd(pt, air, inst, frame),
                .trunc => try self.airTrunc(pt, air, inst, frame),
                inline .int_from_float,
                .int_from_float_optimized,
                .int_from_float_safe,
                .int_from_float_optimized_safe,
                => |tag| try self.airIntFromFloat(pt, air, inst, frame, tag),
                .float_from_int => try self.airFloatFromInt(pt, air, inst, frame),
                .is_named_enum_value => try self.airIsNamedEnumValue(pt, air, inst, frame),
                .int_from_error => try self.airIntFromError(pt, air, inst, frame),
                .tag_name => try self.airTagName(pt, air, inst, frame),
                .error_name => try self.airErrorName(pt, air, inst, frame),
                .error_from_int => try self.airErrorFromInt(pt, air, inst, frame),
                .error_set_has_value => try self.airErrorSetHasValue(pt, air, inst, frame),
                .cmp_lte_errors_len => try self.airCmpLteErrorsLen(pt, air, inst, frame),
                .trap => return os.fault(self.osContext(), .trap),
                .breakpoint => return os.fault(self.osContext(), .breakpoint),
                .unreach => return error.IllegalBehavior,
                .block => return airBlock(air, inst),
                .dbg_inline_block => return airDbgInlineBlock(air, inst),
                .loop => return airLoop(air, inst),
                .repeat => return .{ .repeat = data.repeat.loop_inst },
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
                => |tag| try self.airCmpOp(pt, air, inst, frame, comptime tag.toCmpOp().?),
                .cmp_vector, .cmp_vector_optimized => try self.airCmpVector(pt, air, inst, frame),
                .cond_br => return self.airCondBr(pt, air, inst, frame),
                .switch_br => return self.airSwitchBr(pt, air, inst, frame),
                .loop_switch_br => return self.airLoopSwitchBr(pt, air, inst, frame),
                .switch_dispatch => return self.airSwitchDispatch(pt, air, inst, frame),
                .br => return self.airBr(pt, air, inst, frame),
                .ret, .ret_safe => return self.airRet(pt, air, inst, frame),
                .dbg_stmt,
                .dbg_empty_stmt,
                .dbg_var_ptr,
                .dbg_var_val,
                .dbg_arg_inline,
                .prefetch,
                => continue,
                .ptr_add => try self.airPtrAdd(pt, air, inst, frame),
                .ptr_sub => try self.airPtrSub(pt, air, inst, frame),
                .union_from_enum => try self.airUnionFromEnum(pt, air, inst, frame),
                .runtime_nav_ptr => try self.airRuntimeNavPtr(pt, air, inst),
                .atomic_load => try self.loadOperand(pt, air, data.atomic_load.ptr, frame),
                .atomic_rmw => try self.airAtomicRmw(pt, air, inst, frame),
                .cmpxchg_weak, .cmpxchg_strong => try self.airCmpxchg(pt, air, inst, frame),
                .splat => try self.airSplat(pt, air, inst, frame),
                .array_to_vector => try self.airArrayToVector(pt, air, inst, frame),
                .reduce, .reduce_optimized => try self.airReduce(pt, air, inst, frame),
                .select => try self.airSelect(pt, air, inst, frame),
                .shuffle_one => try self.airShuffleOne(pt, air, inst, frame),
                .shuffle_two => try self.airShuffleTwo(pt, air, inst, frame),
                // * Sema resolves these before it finishes a body, and only `Air.Legalize`, which a
                // backend runs, produces the `legalize_*` instructions.
                .inferred_alloc,
                .inferred_alloc_comptime,
                .legalize_compiler_rt_call,
                .legalize_vec_elem_val,
                .legalize_vec_store_elem,
                => return error.MalformedAir,
                .assembly => try self.airAsm(pt, air, inst, frame),
                .wasm_memory_size => try self.airWasmMemorySize(pt, air, inst),
                .wasm_memory_grow => try self.airWasmMemoryGrow(pt, air, inst, frame),
                .c_va_arg,
                .c_va_copy,
                .c_va_end,
                .c_va_start,
                .addrspace_cast,
                .work_item_id,
                .work_group_size,
                .work_group_id,
                .spirv_runtime_array_len,
                => {
                    self.process.stop = .{ .instruction = tags[@backingInt(inst)] };
                    return error.Unsupported;
                },
            };
        }
        return error.MalformedAir;
    }

    fn airErrReturnTrace(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
    ) Error!Bytes {
        const ty = air.typeOfIndex(inst, &pt.zcu.intern_pool);
        const trace = self.line.?.err_return_trace;
        // * `@errorReturnTrace()` asks for an optional pointer, and popping a trace's index for the
        // pointer itself, which only a function with a trace reads.
        if (ty.zigTypeTag(pt.zcu) == .optional) {
            const trace_bytes = if (trace) |ptr| try self.pointerBytes(pt, ptr) else null;
            return self.wrapOptional(pt, ty, trace_bytes);
        }
        return self.pointerBytes(pt, trace orelse return error.MalformedAir);
    }

    fn airSaveErrReturnTraceIndex(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const ty_pl = air.instructions.items(.data)[@backingInt(inst)].ty_pl;
        const ty = air.typeOfIndex(inst, &zcu.intern_pool);
        const trace = self.line.?.err_return_trace orelse {
            return self.encode(pt, try pt.intValue(ty, 0));
        };
        const index_offset = ty_pl.ty.structFieldOffset(ty_pl.payload, zcu);
        return self.load(offsetPointer(trace, index_offset), ty.abiSize(zcu));
    }

    fn airStore(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!void {
        const bin_op = air.instructions.items(.data)[@backingInt(inst)].bin_op;
        const ptr_ty = air.typeOf(bin_op.lhs, &pt.zcu.intern_pool);
        const ptr = try self.pointer(pt, bin_op.lhs, frame);
        try self.storeTyped(pt, ptr_ty, ptr, try self.operandBytes(pt, bin_op.rhs, frame));
    }

    fn airStructFieldPtr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_pl = air.instructions.items(.data)[@backingInt(inst)].ty_pl;
        const extra = air.extraData(Air.StructField, ty_pl.payload).data;
        return self.fieldPtr(pt, air, inst, extra.struct_operand, extra.field_index, frame);
    }

    fn airStructFieldPtrIndex(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
        field_index: u32,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        return self.fieldPtr(pt, air, inst, ty_op.operand, field_index, frame);
    }

    fn airFieldParentPtr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const ip = &zcu.intern_pool;
        const ty_pl = air.instructions.items(.data)[@backingInt(inst)].ty_pl;
        const extra = air.extraData(Air.FieldParentPtr, ty_pl.payload).data;
        const parent_ptr_ty = air.typeOfIndex(inst, ip);
        const field_ptr_ty = air.typeOf(extra.field_ptr, ip);
        const field_offset =
            compiler.codegen.fieldOffset(parent_ptr_ty, field_ptr_ty, extra.field_index, zcu);
        const field_ptr = try self.pointer(pt, extra.field_ptr, frame);
        return self.pointerBytes(pt, try retreatPointer(field_ptr, field_offset));
    }

    fn airAggFieldVal(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_pl = air.instructions.items(.data)[@backingInt(inst)].ty_pl;
        const extra = air.extraData(Air.StructField, ty_pl.payload).data;
        const aggregate_ty = air.typeOf(extra.struct_operand, &pt.zcu.intern_pool);
        const aggregate = try self.operandBytes(pt, extra.struct_operand, frame);
        return self.fieldValue(pt, aggregate_ty, aggregate, extra.field_index);
    }

    fn airUnionInit(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const arena = self.arena.allocator();
        const ty_pl = air.instructions.items(.data)[@backingInt(inst)].ty_pl;
        const extra = air.extraData(Air.UnionInit, ty_pl.payload).data;
        const union_ty = ty_pl.ty;
        const union_layout = union_ty.unionGetLayout(zcu);
        var bytes: Bytes = try .init(arena, union_ty.abiSize(zcu));
        if (union_layout.tag_size > 0) {
            const tag_ty = union_ty.unionTagTypeHypothetical(zcu);
            const tag = try self.encode(pt, try pt.enumValueFieldIndex(tag_ty, extra.field_index));
            try bytes.copy(arena, union_layout.tagOffset(), tag, 0, union_layout.tag_size);
        }
        const payload = try self.operandBytes(pt, extra.init, frame);
        try bytes.copy(arena, union_ty.structFieldOffset(0, zcu), payload, 0, payload.data.len);
        return bytes;
    }

    fn airGetUnionTag(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const union_ty = air.typeOf(ty_op.operand, &pt.zcu.intern_pool);
        const union_layout = union_ty.unionGetLayout(pt.zcu);
        const union_bytes = try self.operandBytes(pt, ty_op.operand, frame);
        const arena = self.arena.allocator();
        return union_bytes.slice(arena, union_layout.tagOffset(), union_layout.tag_size);
    }

    fn airSetUnionTag(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!void {
        const zcu = pt.zcu;
        const arena = self.arena.allocator();
        const bin_op = air.instructions.items(.data)[@backingInt(inst)].bin_op;
        const union_ty = air.typeOf(bin_op.lhs, &zcu.intern_pool).childType(zcu);
        const union_layout = union_ty.unionGetLayout(zcu);
        const union_ptr = try self.pointer(pt, bin_op.lhs, frame);
        // * Setting the tag leaves the payload undefined, as a new active field starts.
        var bytes: Bytes = try .init(arena, union_layout.abi_size);
        const tag = try self.operandBytes(pt, bin_op.rhs, frame);
        try bytes.copy(arena, union_layout.tagOffset(), tag, 0, union_layout.tag_size);
        try self.memory.store(union_ptr, bytes);
    }

    fn airIntFromPtr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        // * An undefined pointer gives an undefined address, as Sema folds it (see
        // `Sema.zirIntFromPtr`).
        const operand = try self.operandBytes(pt, ty_op.operand, frame);
        if (!operand.isDefined(0, operand.data.len)) {
            return self.encode(pt, try pt.undefValue(ty_op.ty));
        }
        const ptr = try self.pointer(pt, ty_op.operand, frame);
        return self.encode(pt, try pt.intValue(ty_op.ty, ptr.address));
    }

    fn airRetAddr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        call: *const Call,
    ) Error!Bytes {
        const ty = air.typeOfIndex(inst, &pt.zcu.intern_pool);
        return (try self.wordBytes(pt, ty, call.return_address)).?;
    }

    fn airFrameAddress(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        call: *const Call,
    ) Error!Bytes {
        const ty = air.typeOfIndex(inst, &pt.zcu.intern_pool);
        return (try self.wordBytes(pt, ty, call.frame_address)).?;
    }

    fn airPtrFromInt(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const address = try self.scalar(pt, air, ty_op.operand, frame);
        if (address.isUndef(zcu)) return error.IllegalBehavior;
        return self.pointerBytes(pt, .{
            .allocation = null,
            .address = address.toUnsignedInt(zcu),
        });
    }

    fn airBitCast(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
        comptime tag: Air.Inst.Tag,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const operand_ty = air.typeOf(ty_op.operand, &pt.zcu.intern_pool);
        const operand = try self.operandBytes(pt, ty_op.operand, frame);
        const result = try self.bitCast(pt, operand_ty, operand, ty_op.ty);
        if (tag == .bit_cast_safe) {
            const value = try layout.readScalar(self.context(pt), ty_op.ty, result, 0);
            if (!value.isUndef(pt.zcu) and !hasEnumName(pt, value)) {
                try self.safetyPanic(pt, .invalid_enum_value);
            }
        }
        return result;
    }

    fn airIntCast(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
        comptime tag: Air.Inst.Tag,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const operand = try self.scalar(pt, air, ty_op.operand, frame);
        return self.encode(pt, try self.intCast(pt, operand, ty_op.ty, tag));
    }

    fn airFloatCast(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const operand = try self.scalar(pt, air, ty_op.operand, frame);
        return self.encode(pt, try operand.floatCast(ty_op.ty, pt));
    }

    /// A slice lays out its pointer and then its length, a word each.
    fn airSlicePtr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const slice = try self.operandBytes(pt, ty_op.operand, frame);
        return slice.slice(self.arena.allocator(), 0, layout.pointerSize(pt.zcu));
    }

    /// The length follows the pointer (see `airSlicePtr`).
    fn airSliceLen(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const word_size = layout.pointerSize(pt.zcu);
        const slice = try self.operandBytes(pt, ty_op.operand, frame);
        return slice.slice(self.arena.allocator(), word_size, word_size);
    }

    fn airPtrSlicePtrPtr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        return self.pointerBytes(pt, try self.pointer(pt, ty_op.operand, frame));
    }

    fn airPtrSliceLenPtr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const slice_ptr = try self.pointer(pt, ty_op.operand, frame);
        return self.pointerBytes(pt, offsetPointer(slice_ptr, layout.pointerSize(pt.zcu)));
    }

    fn airSlice(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const arena = self.arena.allocator();
        const word_size = layout.pointerSize(pt.zcu);
        const ty_pl = air.instructions.items(.data)[@backingInt(inst)].ty_pl;
        const bin = air.extraData(Air.Bin, ty_pl.payload).data;
        const ptr = try self.operandBytes(pt, bin.lhs, frame);
        const len = try self.operandBytes(pt, bin.rhs, frame);
        var bytes: Bytes = try .init(arena, 2 * word_size);
        try bytes.copy(arena, 0, ptr, 0, ptr.data.len);
        try bytes.copy(arena, word_size, len, 0, len.data.len);
        return bytes;
    }

    fn airMemcpy(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!void {
        const zcu = pt.zcu;
        const bin_op = air.instructions.items(.data)[@backingInt(inst)].bin_op;
        const dest_ty = air.typeOf(bin_op.lhs, &zcu.intern_pool);
        const dest = try self.operandBytes(pt, bin_op.lhs, frame);
        const elem_size = dest_ty.indexableElem(zcu).abiSize(zcu);
        const size = try self.indexableLen(pt, dest_ty, dest) * elem_size;
        const source_ptr = try self.indexablePtr(pt, try self.operandBytes(pt, bin_op.rhs, frame));
        const source = try self.load(source_ptr, size);
        try self.memory.store(try self.indexablePtr(pt, dest), source);
    }

    fn airMemset(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!void {
        const zcu = pt.zcu;
        const bin_op = air.instructions.items(.data)[@backingInt(inst)].bin_op;
        const dest_ty = air.typeOf(bin_op.lhs, &zcu.intern_pool);
        const dest = try self.operandBytes(pt, bin_op.lhs, frame);
        const elem = try self.operandBytes(pt, bin_op.rhs, frame);
        const elem_size = dest_ty.indexableElem(zcu).abiSize(zcu);
        const start = try self.indexablePtr(pt, dest);
        for (0..@intCast(try self.indexableLen(pt, dest_ty, dest))) |index| {
            try self.memory.store(offsetPointer(start, index * elem_size), elem);
        }
    }

    fn airPtrElemVal(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const bin_op = air.instructions.items(.data)[@backingInt(inst)].bin_op;
        const base_ty = air.typeOf(bin_op.lhs, &zcu.intern_pool);
        const elem_ptr = try self.elemPtr(pt, air, base_ty, bin_op.lhs, bin_op.rhs, frame);
        return self.load(elem_ptr, base_ty.indexableElem(zcu).abiSize(zcu));
    }

    fn airArrayElemVal(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const bin_op = air.instructions.items(.data)[@backingInt(inst)].bin_op;
        const array_ty = air.typeOf(bin_op.lhs, &pt.zcu.intern_pool);
        const index = (try self.scalar(pt, air, bin_op.rhs, frame)).toUnsignedInt(pt.zcu);
        return self.elemValue(pt, array_ty, try self.operandBytes(pt, bin_op.lhs, frame), index);
    }

    fn airPtrElemPtr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_pl = air.instructions.items(.data)[@backingInt(inst)].ty_pl;
        const bin = air.extraData(Air.Bin, ty_pl.payload).data;
        const base_ty = air.typeOf(bin.lhs, &pt.zcu.intern_pool);
        return self.pointerBytes(pt, try self.elemPtr(pt, air, base_ty, bin.lhs, bin.rhs, frame));
    }

    fn airArrayToSlice(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const arena = self.arena.allocator();
        const word_size = layout.pointerSize(zcu);
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const array_len = air.typeOf(ty_op.operand, &zcu.intern_pool).childType(zcu).arrayLen(zcu);
        const len = try self.encode(pt, try pt.intValue(.fromInterned(.usize_type), array_len));
        var bytes: Bytes = try .init(arena, 2 * word_size);
        try bytes.copy(arena, 0, try self.operandBytes(pt, ty_op.operand, frame), 0, word_size);
        try bytes.copy(arena, word_size, len, 0, word_size);
        return bytes;
    }

    fn airErrUnionPayloadPtrSet(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const eu_ty = air.typeOf(ty_op.operand, &zcu.intern_pool).childType(zcu);
        const payload_ty = eu_ty.errorUnionPayload(zcu);
        const eu_ptr = try self.pointer(pt, ty_op.operand, frame);
        const error_offset = compiler.codegen.errUnionErrorOffset(payload_ty, zcu);
        const zero_error = try self.encode(pt, try pt.intValue(try pt.errorIntType(), 0));
        try self.memory.store(offsetPointer(eu_ptr, error_offset), zero_error);
        const payload_offset = compiler.codegen.errUnionPayloadOffset(payload_ty, zcu);
        return self.pointerBytes(pt, offsetPointer(eu_ptr, payload_offset));
    }

    fn airIsErr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
        comptime tag: Air.Inst.Tag,
    ) Error!Bytes {
        const un_op = air.instructions.items(.data)[@backingInt(inst)].un_op;
        const is_ptr = tag == .is_err_ptr or tag == .is_non_err_ptr;
        const operand_ty = air.typeOf(un_op, &pt.zcu.intern_pool);
        const eu_ty = if (is_ptr) operand_ty.childType(pt.zcu) else operand_ty;
        const eu = if (is_ptr)
            try self.loadOperand(pt, air, un_op, frame)
        else
            try self.operandBytes(pt, un_op, frame);
        const error_value = try self.errorValue(pt, eu_ty, eu) orelse {
            return self.encode(pt, .undef_bool);
        };
        const want_err = tag == .is_err or tag == .is_err_ptr;
        return self.encode(pt, .makeBool((error_value != 0) == want_err));
    }

    /// Continues with the error branch, which is noreturn, when the error union is an error;
    /// otherwise stores the payload in the frame and returns null.
    fn airTry(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        call: *Call,
    ) Error!?Flow {
        const unwrapped = air.unwrapTry(inst);
        const eu_ty = air.typeOf(unwrapped.error_union, &pt.zcu.intern_pool);
        const eu = try self.operandBytes(pt, unwrapped.error_union, call.frame);
        const error_value = try self.errorValue(pt, eu_ty, eu) orelse return error.IllegalBehavior;
        if (error_value != 0) return .{ .branch = unwrapped.else_body };
        call.frame[@backingInt(inst)] = try self.payloadOfErrorUnion(pt, eu_ty, eu);
        return null;
    }

    /// `airTry` through a pointer to the error union: the result is a pointer to the payload.
    fn airTryPtr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        call: *Call,
    ) Error!?Flow {
        const zcu = pt.zcu;
        const unwrapped = air.unwrapTryPtr(inst);
        const eu_ptr_ty = air.typeOf(unwrapped.error_union_ptr, &zcu.intern_pool);
        const eu_ty = eu_ptr_ty.childType(zcu);
        const eu_ptr = try self.pointer(pt, unwrapped.error_union_ptr, call.frame);
        const eu = try self.loadTyped(pt, eu_ptr_ty, eu_ptr);
        const error_value = try self.errorValue(pt, eu_ty, eu) orelse return error.IllegalBehavior;
        if (error_value != 0) return .{ .branch = unwrapped.else_body };
        const payload_ty = eu_ty.errorUnionPayload(zcu);
        const payload_offset = compiler.codegen.errUnionPayloadOffset(payload_ty, zcu);
        const payload_ptr = offsetPointer(eu_ptr, payload_offset);
        call.frame[@backingInt(inst)] = try self.pointerBytes(pt, payload_ptr);
        return null;
    }

    fn airUnwrapErrUnionPayload(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const eu_ty = air.typeOf(ty_op.operand, &pt.zcu.intern_pool);
        const eu = try self.operandBytes(pt, ty_op.operand, frame);
        return self.payloadOfErrorUnion(pt, eu_ty, eu);
    }

    fn airUnwrapErrUnionErr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
        comptime tag: Air.Inst.Tag,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const operand_ty = air.typeOf(ty_op.operand, &zcu.intern_pool);
        const is_ptr = tag == .unwrap_errunion_err_ptr;
        const eu_ty = if (is_ptr) operand_ty.childType(zcu) else operand_ty;
        const eu = if (is_ptr)
            try self.loadOperand(pt, air, ty_op.operand, frame)
        else
            try self.operandBytes(pt, ty_op.operand, frame);
        const payload_ty = eu_ty.errorUnionPayload(zcu);
        const error_offset = compiler.codegen.errUnionErrorOffset(payload_ty, zcu);
        return eu.slice(self.arena.allocator(), error_offset, ty_op.ty.abiSize(zcu));
    }

    fn airUnwrapErrUnionPayloadPtr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const eu_ty = air.typeOf(ty_op.operand, &zcu.intern_pool).childType(zcu);
        const payload_ty = eu_ty.errorUnionPayload(zcu);
        const eu_ptr = try self.pointer(pt, ty_op.operand, frame);
        const payload_offset = compiler.codegen.errUnionPayloadOffset(payload_ty, zcu);
        return self.pointerBytes(pt, offsetPointer(eu_ptr, payload_offset));
    }

    fn airWrapErrUnionPayload(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const zero_error = try self.encode(pt, try pt.intValue(try pt.errorIntType(), 0));
        const payload = try self.operandBytes(pt, ty_op.operand, frame);
        return self.wrapErrorUnion(pt, ty_op.ty, zero_error, payload);
    }

    fn airWrapErrUnionErr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const error_bytes = try self.operandBytes(pt, ty_op.operand, frame);
        return self.wrapErrorUnion(pt, ty_op.ty, error_bytes, null);
    }

    fn airOptionalPayload(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const optional = try self.operandBytes(pt, ty_op.operand, frame);
        return optional.slice(self.arena.allocator(), 0, ty_op.ty.abiSize(pt.zcu));
    }

    fn airWrapOptional(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        return self.wrapOptional(pt, ty_op.ty, try self.operandBytes(pt, ty_op.operand, frame));
    }

    fn airOptionalPayloadPtrSet(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const optional_ty = air.typeOf(ty_op.operand, &zcu.intern_pool).childType(zcu);
        const optional_ptr = try self.pointer(pt, ty_op.operand, frame);
        // * A pointer-like optional is non-null once its payload is stored; any other marks itself
        // non-null in the flag byte after its payload.
        if (!optional_ty.optionalReprIsPayload(zcu)) {
            const payload_size = optional_ty.optionalChild(zcu).abiSize(zcu);
            const non_null = try self.encode(pt, try pt.intValue(.fromInterned(.u8_type), 1));
            try self.memory.store(offsetPointer(optional_ptr, payload_size), non_null);
        }
        return self.pointerBytes(pt, optional_ptr);
    }

    fn airIsNull(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
        comptime tag: Air.Inst.Tag,
    ) Error!Bytes {
        const un_op = air.instructions.items(.data)[@backingInt(inst)].un_op;
        const is_ptr = tag == .is_null_ptr or tag == .is_non_null_ptr;
        const operand_ty = air.typeOf(un_op, &pt.zcu.intern_pool);
        const optional_ty = if (is_ptr) operand_ty.childType(pt.zcu) else operand_ty;
        const optional = if (is_ptr)
            try self.loadOperand(pt, air, un_op, frame)
        else
            try self.operandBytes(pt, un_op, frame);
        const is_null = layout.optionalIsNull(pt.zcu, optional_ty, optional, 0) orelse {
            return self.encode(pt, .undef_bool);
        };
        const want_null = tag == .is_null or tag == .is_null_ptr;
        return self.encode(pt, .makeBool(is_null == want_null));
    }

    fn airMulAdd(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const pl_op = air.instructions.items(.data)[@backingInt(inst)].pl_op;
        const bin = air.extraData(Air.Bin, pl_op.payload).data;
        return self.encode(pt, try self.mulAdd(
            pt,
            air.typeOfIndex(inst, &pt.zcu.intern_pool),
            try self.scalar(pt, air, bin.lhs, frame),
            try self.scalar(pt, air, bin.rhs, frame),
            try self.scalar(pt, air, pl_op.operand, frame),
        ));
    }

    fn airTrunc(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const operand_ty = air.typeOf(ty_op.operand, &pt.zcu.intern_pool);
        const info = ty_op.ty.scalarType(pt.zcu).intInfo(pt.zcu);
        const operand = try self.scalar(pt, air, ty_op.operand, frame);
        const sema = &self.line.?.sema;
        const truncated =
            try arith.truncate(sema, operand, operand_ty, ty_op.ty, info.signedness, info.bits);
        return self.encode(pt, truncated);
    }

    fn airIntFromFloat(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
        comptime tag: Air.Inst.Tag,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const operand = try self.scalar(pt, air, ty_op.operand, frame);
        return self.encode(pt, try self.intFromFloat(pt, operand, ty_op.ty, tag));
    }

    fn airFloatFromInt(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const operand = try self.scalar(pt, air, ty_op.operand, frame);
        return self.encode(pt, try self.floatFromInt(pt, operand, ty_op.ty));
    }

    fn airIsNamedEnumValue(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const un_op = air.instructions.items(.data)[@backingInt(inst)].un_op;
        const operand = try self.scalar(pt, air, un_op, frame);
        if (operand.isUndef(zcu)) return self.encode(pt, .undef_bool);
        const field_index = operand.typeOf(zcu).enumTagFieldIndex(operand, zcu);
        return self.encode(pt, .makeBool(field_index != null));
    }

    fn airIntFromError(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const operand = try self.scalar(pt, air, ty_op.operand, frame);
        return self.encode(pt, try intFromError(pt, operand, ty_op.ty));
    }

    fn airTagName(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const un_op = air.instructions.items(.data)[@backingInt(inst)].un_op;
        const operand = try self.scalar(pt, air, un_op, frame);
        const slice_ty = air.typeOfIndex(inst, &pt.zcu.intern_pool);
        return self.encode(pt, try self.tagName(pt, operand, slice_ty));
    }

    fn airErrorName(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const un_op = air.instructions.items(.data)[@backingInt(inst)].un_op;
        const operand = try self.scalar(pt, air, un_op, frame);
        const slice_ty = air.typeOfIndex(inst, &pt.zcu.intern_pool);
        return self.encode(pt, try self.errorName(pt, operand, slice_ty));
    }

    fn airErrorFromInt(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const operand = try self.scalar(pt, air, ty_op.operand, frame);
        return self.encode(pt, try errorFromInt(pt, operand, ty_op.ty));
    }

    fn airErrorSetHasValue(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const error_value = (try self.scalar(pt, air, ty_op.operand, frame)).toUnsignedInt(pt.zcu);
        const name = layout.errorName(pt, error_value) orelse return error.IllegalBehavior;
        return self.encode(pt, .makeBool(ty_op.ty.errorSetHasField(name, pt.zcu)));
    }

    fn airCmpLteErrorsLen(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const un_op = air.instructions.items(.data)[@backingInt(inst)].un_op;
        const error_value = (try self.scalar(pt, air, un_op, frame)).toUnsignedInt(pt.zcu);
        return self.encode(pt, .makeBool(error_value <= layout.errorCount(pt)));
    }

    /// Enters the body of the block `inst`, as `codegen.c.lowerBlock` lowers one. A branch to the
    /// block leaves it, and stores the branch's value in the frame as the block's result.
    fn airBlock(air: *const Air, inst: Air.Inst.Index) Flow {
        return .{ .enter = .{ .kind = .{ .block = inst }, .body = air.unwrapBlock(inst).body } };
    }

    /// `airBlock` for a block a call inlined.
    fn airDbgInlineBlock(air: *const Air, inst: Air.Inst.Index) Flow {
        const block_body = air.unwrapDbgBlock(inst).body;
        return .{ .enter = .{ .kind = .{ .block = inst }, .body = block_body } };
    }

    /// Enters a loop's body, which runs again at each repeat of the loop until a branch to the
    /// loop leaves it, storing the branch's value in the frame as the loop's result.
    fn airLoop(air: *const Air, inst: Air.Inst.Index) Flow {
        return .{ .enter = .{ .kind = .{ .loop = inst }, .body = air.unwrapBlock(inst).body } };
    }

    fn airCmpOp(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
        op: std.math.CompareOperator,
    ) Error!Bytes {
        const bin_op = air.instructions.items(.data)[@backingInt(inst)].bin_op;
        const result = try self.compareOperands(pt, air, bin_op.lhs, bin_op.rhs, frame, op);
        return self.encode(pt, result);
    }

    fn airCmpVector(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_pl = air.instructions.items(.data)[@backingInt(inst)].ty_pl;
        const extra = air.extraData(Air.VectorCmp, ty_pl.payload).data;
        const op = extra.compareOperator();
        return self.encode(pt, try self.compareOperands(pt, air, extra.lhs, extra.rhs, frame, op));
    }

    /// Continues with the branch the condition selects, which is noreturn.
    fn airCondBr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Flow {
        const cond_br = air.unwrapCondBr(inst);
        const condition = try self.scalar(pt, air, cond_br.condition, frame);
        // ! Branching on an undefined condition is illegal behavior.
        if (condition.isUndef(pt.zcu)) return error.IllegalBehavior;
        const branch = if (condition.toBool()) cond_br.then_body else cond_br.else_body;
        return .{ .branch = branch };
    }

    /// Continues with the case the operand selects, which is noreturn.
    fn airSwitchBr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Flow {
        const sw = air.unwrapSwitch(inst);
        const operand = try self.scalar(pt, air, sw.operand, frame);
        return .{ .branch = try self.switchCase(pt, air, sw, operand, frame) };
    }

    /// Enters the case the operand selects. Each dispatch back to this switch continues with the
    /// case its operand selects, until a case leaves the switch some other way.
    fn airLoopSwitchBr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Flow {
        const sw = air.unwrapSwitch(inst);
        const operand = try self.scalar(pt, air, sw.operand, frame);
        const case_body = try self.switchCase(pt, air, sw, operand, frame);
        return .{ .enter = .{ .kind = .{ .loop_switch = inst }, .body = case_body } };
    }

    fn airSwitchDispatch(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Flow {
        const br = air.instructions.items(.data)[@backingInt(inst)].br;
        const value = try self.operandBytes(pt, br.operand, frame);
        return .{ .dispatch = .{ .block = br.block_inst, .value = value } };
    }

    fn airBr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Flow {
        const br = air.instructions.items(.data)[@backingInt(inst)].br;
        const value = try self.operandBytes(pt, br.operand, frame);
        return .{ .br = .{ .block = br.block_inst, .value = value } };
    }

    fn airRet(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Flow {
        const un_op = air.instructions.items(.data)[@backingInt(inst)].un_op;
        return .{ .@"return" = try self.operandBytes(pt, un_op, frame) };
    }

    fn airPtrAdd(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_pl = air.instructions.items(.data)[@backingInt(inst)].ty_pl;
        const bin = air.extraData(Air.Bin, ty_pl.payload).data;
        const ptr_ty = air.typeOfIndex(inst, &pt.zcu.intern_pool);
        return self.pointerBytes(pt, try self.elemPtr(pt, air, ptr_ty, bin.lhs, bin.rhs, frame));
    }

    fn airPtrSub(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const ty_pl = air.instructions.items(.data)[@backingInt(inst)].ty_pl;
        const bin = air.extraData(Air.Bin, ty_pl.payload).data;
        const ptr_ty = air.typeOfIndex(inst, &zcu.intern_pool);
        const ptr = try self.pointer(pt, bin.lhs, frame);
        const elem_size = ptr_ty.indexableElem(zcu).abiSize(zcu);
        const offset = (try self.scalar(pt, air, bin.rhs, frame)).toUnsignedInt(zcu) * elem_size;
        return self.pointerBytes(pt, try retreatPointer(ptr, offset));
    }

    fn airUnionFromEnum(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const tag = try self.scalar(pt, air, ty_op.operand, frame);
        const payload_ty = ty_op.ty.unionFieldType(tag, pt.zcu) orelse return error.MalformedAir;
        const payload = try payload_ty.onePossibleValue(pt) orelse return error.MalformedAir;
        return self.encode(pt, try pt.unionValue(ty_op.ty, tag, payload));
    }

    fn airRuntimeNavPtr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
    ) Error!Bytes {
        const ty_nav = air.instructions.items(.data)[@backingInt(inst)].ty_nav;
        const id = try layout.namedAllocation(self.context(pt), .{ .nav = ty_nav.nav });
        return self.pointerBytes(pt, .{ .allocation = id, .address = self.memory.get(id).address });
    }

    fn airAtomicRmw(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const pl_op = air.instructions.items(.data)[@backingInt(inst)].pl_op;
        const extra = air.extraData(Air.AtomicRmw, pl_op.payload).data;
        const ptr_ty = air.typeOf(pl_op.operand, &zcu.intern_pool);
        const ptr = try self.pointer(pt, pl_op.operand, frame);
        const stored = try self.loadTyped(pt, ptr_ty, ptr);
        // * A run is single-threaded, so ordering has nothing to order.
        const new_value = if (extra.op() == .Xchg)
            try self.operandBytes(pt, extra.operand, frame)
        else new_value: {
            const elem_ty = ptr_ty.childType(zcu);
            const old = try layout.readScalar(self.context(pt), elem_ty, stored, 0);
            const operand_value = try self.scalar(pt, air, extra.operand, frame);
            const new = try self.atomicRmwValue(elem_ty, old, operand_value, extra.op());
            break :new_value try self.encode(pt, new);
        };
        try self.storeTyped(pt, ptr_ty, ptr, new_value);
        return stored;
    }

    fn airCmpxchg(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ip = &pt.zcu.intern_pool;
        const ty_pl = air.instructions.items(.data)[@backingInt(inst)].ty_pl;
        const extra = air.extraData(Air.Cmpxchg, ty_pl.payload).data;
        const ptr_ty = air.typeOf(extra.ptr, ip);
        const ptr = try self.pointer(pt, extra.ptr, frame);
        const stored = try self.loadTyped(pt, ptr_ty, ptr);
        // * As compiled code does, the exchange compares the bits: a match stores the new value and
        // gives null, anything else gives the value it found.
        const swapped = bytesEqual(stored, try self.operandBytes(pt, extra.expected_value, frame));
        if (swapped) {
            const new_value = try self.operandBytes(pt, extra.new_value, frame);
            try self.storeTyped(pt, ptr_ty, ptr, new_value);
        }
        return self.wrapOptional(pt, air.typeOfIndex(inst, ip), if (swapped) null else stored);
    }

    fn airSplat(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const operand = try self.scalar(pt, air, ty_op.operand, frame);
        return self.encode(pt, try pt.aggregateSplatValue(ty_op.ty, operand));
    }

    fn airArrayToVector(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const ty_op = air.instructions.items(.data)[@backingInt(inst)].ty_op;
        const array_ty = air.typeOf(ty_op.operand, &zcu.intern_pool);
        const elem_ty = array_ty.childType(zcu);
        const array = try self.operandBytes(pt, ty_op.operand, frame);
        const elems = try self.arena.allocator().alloc(Index, @intCast(ty_op.ty.vectorLen(zcu)));
        for (elems, 0..) |*elem, index| {
            const elem_bytes = try self.elemValue(pt, array_ty, array, index);
            elem.* = (try layout.readScalar(self.context(pt), elem_ty, elem_bytes, 0)).toIntern();
        }
        return self.encode(pt, try pt.aggregateValue(ty_op.ty, elems));
    }

    fn airReduce(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const reduce_data = air.instructions.items(.data)[@backingInt(inst)].reduce;
        const operand_ty = air.typeOf(reduce_data.operand, &pt.zcu.intern_pool);
        const operand_value = try self.scalar(pt, air, reduce_data.operand, frame);
        const reduced = try self.reduceValue(pt, operand_value, operand_ty, reduce_data.operation);
        return self.encode(pt, reduced);
    }

    fn airSelect(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const pl_op = air.instructions.items(.data)[@backingInt(inst)].pl_op;
        const bin = air.extraData(Air.Bin, pl_op.payload).data;
        const pred = try self.scalar(pt, air, pl_op.operand, frame);
        const lhs = try self.scalar(pt, air, bin.lhs, frame);
        const rhs = try self.scalar(pt, air, bin.rhs, frame);
        const ty = air.typeOfIndex(inst, &zcu.intern_pool);
        const elems = try self.arena.allocator().alloc(Index, ty.vectorLen(zcu));
        for (elems, 0..) |*elem, index| {
            const pred_elem = try pred.elemValue(pt, index);
            elem.* = if (pred_elem.isUndef(zcu))
                (try pt.undefValue(ty.childType(zcu))).toIntern()
            else
                (try (if (pred_elem.toBool()) lhs else rhs).elemValue(pt, index)).toIntern();
        }
        return self.encode(pt, try pt.aggregateValue(ty, elems));
    }

    fn airShuffleOne(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const shuffle = air.unwrapShuffleOne(pt.zcu, inst);
        const operand = try self.scalar(pt, air, shuffle.operand, frame);
        const elems = try self.arena.allocator().alloc(Index, shuffle.mask.len);
        for (elems, shuffle.mask) |*elem, mask_elem| elem.* = switch (mask_elem.unwrap()) {
            .elem => |index| (try operand.elemValue(pt, index)).toIntern(),
            .value => |value| value,
        };
        return self.encode(pt, try pt.aggregateValue(shuffle.result_ty, elems));
    }

    fn airShuffleTwo(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const shuffle = air.unwrapShuffleTwo(pt.zcu, inst);
        const operand_a = try self.scalar(pt, air, shuffle.operand_a, frame);
        const operand_b = try self.scalar(pt, air, shuffle.operand_b, frame);
        const elems = try self.arena.allocator().alloc(Index, shuffle.mask.len);
        const elem_ty = shuffle.result_ty.childType(pt.zcu);
        for (elems, shuffle.mask) |*elem, mask_elem| elem.* = switch (mask_elem.unwrap()) {
            .a_elem => |index| (try operand_a.elemValue(pt, index)).toIntern(),
            .b_elem => |index| (try operand_b.elemValue(pt, index)).toIntern(),
            .undef => (try pt.undefValue(elem_ty)).toIntern(),
        };
        return self.encode(pt, try pt.aggregateValue(shuffle.result_ty, elems));
    }

    fn airWasmMemorySize(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
    ) Error!Bytes {
        const pl_op = air.instructions.items(.data)[@backingInt(inst)].pl_op;
        const size = try arch.memorySize(self.osContext(), pl_op.payload);
        return (try self.wordBytes(pt, air.typeOfIndex(inst, &pt.zcu.intern_pool), size)).?;
    }

    fn airWasmMemoryGrow(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const pl_op = air.instructions.items(.data)[@backingInt(inst)].pl_op;
        // ? The delta is a `usize`, which always fits in a word.
        const delta = (try self.word(pt, air, pl_op.operand, frame)).?;
        const previous = try arch.memoryGrow(self.osContext(), pl_op.payload, delta);
        return (try self.wordBytes(pt, air.typeOfIndex(inst, &pt.zcu.intern_pool), previous)).?;
    }

    /// Calls the callee: an external function's result is stored in the frame, and null returned;
    /// a Zig function's call is returned, to run in the loop the caller runs in (see `runFunc`).
    fn airCall(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []Bytes,
    ) Error!?Flow {
        const zcu = pt.zcu;
        const ip = &zcu.intern_pool;
        const call = air.unwrapCall(inst);
        const interned_callee = call.callee.toInterned();
        const callee: Index = if (interned_callee) |callee| switch (ip.indexToKey(callee)) {
            .func, .@"extern" => callee,
            .ptr => function: {
                const ptr = try layout.pointerOf(self.context(pt), .fromInterned(callee));
                break :function self.functionAt(ptr) orelse return error.CalleeNotCallable;
            },
            else => return error.CalleeNotCallable,
        } else function: {
            const ptr = try self.pointer(pt, call.callee, frame);
            break :function self.functionAt(ptr) orelse return error.IllegalBehavior;
        };

        switch (ip.indexToKey(callee)) {
            .@"extern" => |ext| {
                frame[@backingInt(inst)] = try self.callExtern(pt, air, ext, call.args, frame);
                return null;
            },
            .func => |func| if (func.generic_owner == self.capture_func) {
                assert(self.capture_func != .none);
                try self.capture(pt, func, call.args, frame);
                frame[@backingInt(inst)] = try self.zeroBytes(0);
                return null;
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
        return .{ .call = .{ .func = callee, .args = args[0..arg_count] } };
    }

    /// Stores the value a call to `func`, an instance of `capture_func`, passes as `captured`. A
    /// value of a comptime-only type is the instance's comptime argument, and one of a type with
    /// one possible value isn't passed at all (see `airCall`); any other is the call's argument,
    /// read back while the locals it may point to are still live (see `layout.read`).
    fn capture(
        self: *Interpreter,
        pt: PerThread,
        func: compiler.InternPool.Key.Func,
        args: []const Air.Inst.Ref,
        frame: []const Bytes,
    ) Error!void {
        const zcu = pt.zcu;
        const ip = &zcu.intern_pool;
        const comptime_args = func.comptime_args.get(ip);
        assert(comptime_args.len == 1);

        if (comptime_args[0] != .none) {
            self.captured = .fromInterned(comptime_args[0]);
            return;
        }
        const param_ty: Type = .fromInterned(zcu.typeToFunc(.fromInterned(func.ty)).?.param_types
            .get(ip)[0]);
        if (try param_ty.onePossibleValue(pt)) |value| {
            self.captured = value;
            return;
        }
        assert(args.len == 1);
        var promoted: layout.Promoted = .empty;
        const bytes = try self.operandBytes(pt, args[0], frame);
        self.captured = try layout.read(self.context(pt), &promoted, param_ty, bytes, 0);
    }

    /// The function whose code is the allocation `id`, if it is a function's code.
    fn functionOf(self: *Interpreter, id: Memory.Allocation.Id) ?Index {
        const allocation = self.memory.get(id);
        return switch (allocation.origin) {
            .function => |func| func,
            .local, .global, .constant, .mapping, .stack => null,
        };
    }

    /// The function a call through `ptr` runs: the one whose code starts at its address, or the one
    /// at an address its architecture gives functions apart from memory (see
    /// `arch.Architecture.functionAt`). A pointer anywhere else, even into a function's code,
    /// doesn't address a function to call.
    fn functionAt(self: *Interpreter, ptr: Pointer) ?Index {
        if (arch.current.functionAt) |architectureFunctionAt| {
            if (ptr.allocation == null) return architectureFunctionAt(&self.memory, ptr.address);
        }
        const id = ptr.allocation orelse self.memory.find(ptr.address) orelse return null;
        if (ptr.address != self.memory.get(id).address) return null;
        return self.functionOf(id);
    }

    /// Runs inline assembly through the operating system the interpreter presents (see
    /// `os.assembly`), and writes the word it returns out as the instruction's result.
    fn airAsm(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const unwrapped = air.unwrapAsm(inst);
        const arena = self.arena.allocator();

        const outputs = try arena.alloc([]const u8, unwrapped.outputs.len);
        var output_iterator = unwrapped.iterateOutputs();
        while (output_iterator.next()) |output| {
            // ? An output bound to a pointer writes memory the instruction names, which only the
            // instruction's own semantics could say; the result output is the instruction's value.
            if (output.operand != .none) {
                self.process.stop = .{ .assembly = unwrapped.source };
                return error.Unsupported;
            }
            outputs[output.index] = output.constraint;
        }

        const inputs = try arena.alloc(os.Operand, unwrapped.inputs.len);
        var input_iterator = unwrapped.iterateInputs();
        while (input_iterator.next()) |input| {
            const value = try self.word(pt, air, input.operand, frame) orelse {
                self.process.stop = .{ .assembly = unwrapped.source };
                return error.Unsupported;
            };
            inputs[input.index] = .{ .constraint = input.constraint, .value = value };
        }

        const target = zcu.getTarget();
        const result = try os.assembly(self.osContext(), target, unwrapped.source, outputs, inputs);
        try self.runHandlers(pt);
        return try self.wordBytes(pt, air.typeOfIndex(inst, &zcu.intern_pool), result) orelse {
            self.process.stop = .{ .assembly = unwrapped.source };
            return error.Unsupported;
        };
    }

    /// Calls an external function, which the interpreter provides itself (see `debug`) or the
    /// operating system it presents does (see `os.call`), and writes the word it returns out as the
    /// call's result.
    fn callExtern(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        ext: compiler.InternPool.Key.Extern,
        args: []const Air.Inst.Ref,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const ip = &zcu.intern_pool;
        const name = ext.name.toSlice(ip);

        const words = try self.arena.allocator().alloc(u64, args.len);
        for (args, words) |ref, *argument| {
            argument.* = try self.word(pt, air, ref, frame) orelse {
                self.process.stop = .{ .function = name };
                return error.Unsupported;
            };
        }

        const library = ext.lib_name.toSlice(ip);
        const from_interpreter =
            if (library) |module| std.mem.eql(u8, module, debug.module) else false;
        const debug_context: debug.Context =
            .{ .pt = pt, .os = self.osContext(), .bodies = &self.bodies };
        const result = if (from_interpreter)
            try debug.call(debug_context, name, words)
        else
            try os.call(self.osContext(), zcu.getTarget(), library, name, words);
        try self.runHandlers(pt);
        const return_ty: Type = .fromInterned(zcu.typeToFunc(.fromInterned(ext.ty)).?.return_type);
        return try self.wordBytes(pt, return_ty, result) orelse {
            self.process.stop = .{ .function = name };
            return error.Unsupported;
        };
    }

    /// Runs the calls the operating system makes into the program as a request returns to it, such
    /// as signal handlers (see `os.takeHandler`), each as a call the running function makes. A
    /// handler gets as many of the call's arguments as it declares parameters, and 0 for any it
    /// declares past those.
    fn runHandlers(self: *Interpreter, pt: PerThread) Error!void {
        const zcu = pt.zcu;
        while (try os.takeHandler(self.osContext())) |handler_call| {
            const handler: Pointer = .{ .allocation = null, .address = handler_call.address };
            const func = self.functionAt(handler) orelse return error.IllegalBehavior;
            const func_ty = zcu.typeToFunc(.fromInterned(zcu.intern_pool.typeOf(func))).?;
            const params = func_ty.param_types.get(&zcu.intern_pool);
            const args = try self.arena.allocator().alloc(Bytes, params.len);
            for (params, args, 0..) |param, *arg, index| {
                const given = index < handler_call.argument_count;
                const argument_word = if (given) handler_call.arguments[index] else 0;
                // ! A handler takes words; a parameter a word can't fill is the program's mistake.
                arg.* = try self.wordBytes(pt, .fromInterned(param), argument_word) orelse {
                    return error.IllegalBehavior;
                };
            }
            _ = try self.runFunc(pt, func, args);
            try os.endHandler(self.osContext(), handler_call);
        }
    }

    /// What a request to the operating system reaches (see `os.Context`).
    fn osContext(self: *Interpreter) os.Context {
        return .{
            .memory = &self.memory,
            .process = &self.process,
            .arena = self.arena.allocator(),
        };
    }

    /// An operand as the word a register or a host function's argument carries: its bytes as
    /// memory stores them, read in the target's byte order and sign-extended when its type is
    /// signed. An undefined byte is what Debug fills it with, as the bits a register would carry.
    /// Returns null for a type other than those `wordInfo` lists.
    fn word(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        ref: Air.Inst.Ref,
        frame: []const Bytes,
    ) Error!?u64 {
        const zcu = pt.zcu;
        const info = wordInfo(zcu, air.typeOf(ref, &zcu.intern_pool)) orelse return null;
        const bytes = try self.operandBytes(pt, ref, frame);
        const endian = zcu.getTarget().cpu.arch.endian();
        const raw = std.mem.readVarInt(u64, bytes.data[0..info.size], endian);
        return info.extend(raw);
    }

    /// The bytes of the value of type `ty` that `word_value` carries, as a register or a host
    /// function's return value carries it: its low bits in the target's byte order, sign-extended
    /// over the type's padding when the type is signed. Returns null for a type other than those
    /// `wordInfo` lists.
    fn wordBytes(self: *Interpreter, pt: PerThread, ty: Type, word_value: u64) Error!?Bytes {
        const zcu = pt.zcu;
        if (!ty.hasRuntimeBits(zcu)) return try self.zeroBytes(0);
        const info = wordInfo(zcu, ty) orelse return null;

        var buffer: [8]u8 = undefined;
        std.mem.writeInt(u64, &buffer, info.extend(word_value), zcu.getTarget().cpu.arch.endian());
        const data = switch (zcu.getTarget().cpu.arch.endian()) {
            .little => buffer[0..info.size],
            .big => buffer[buffer.len - info.size ..],
        };
        return try Bytes.fromDefined(self.arena.allocator(), data);
    }

    /// The bytes of an operand: an interned constant written out, or an earlier result.
    fn operandBytes(
        self: *Interpreter,
        pt: PerThread,
        ref: Air.Inst.Ref,
        frame: []const Bytes,
    ) Error!Bytes {
        if (ref.toInterned()) |ip_index| return self.encode(pt, .fromInterned(ip_index));
        return frame[@backingInt(ref.toIndex().?)];
    }

    /// An operand read back as a compiler value, for the compiler's folds: an interned constant as
    /// it is, an earlier result through `layout.readScalar`.
    fn scalar(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        ref: Air.Inst.Ref,
        frame: []const Bytes,
    ) Error!Value {
        if (ref.toInterned()) |ip_index| return .fromInterned(ip_index);
        const ty = air.typeOf(ref, &pt.zcu.intern_pool);
        return layout.readScalar(self.context(pt), ty, frame[@backingInt(ref.toIndex().?)], 0);
    }

    /// An operand read as a pointer. An undefined pointer is illegal behavior.
    fn pointer(
        self: *Interpreter,
        pt: PerThread,
        ref: Air.Inst.Ref,
        frame: []const Bytes,
    ) Error!Pointer {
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
        const size = elem_ty.abiSize(zcu);
        const alignment = ptr_ty.ptrAlignment(zcu);
        try self.reserveStack(pt, size, alignment);
        const id = try self.memory.allocate(.{ .local = elem_ty }, size, alignment);
        try call.locals.append(self.arena.allocator(), id);
        return .{ .allocation = id, .address = self.memory.get(id).address };
    }

    /// Lowers the stack pointer past `size` bytes at `alignment`, as a backend places a local in
    /// its call's frame, so the program's locals use the stack up as compiled code's do; the local
    /// itself is an allocation of its own, which checks every access to it. The call's return
    /// gives the space back (see `runFunc`).
    fn reserveStack(
        self: *Interpreter,
        pt: PerThread,
        size: u64,
        alignment: compiler.InternPool.Alignment,
    ) Error!void {
        const line = self.line.?;
        const stack_address = self.memory.get(try self.stackAllocation(pt)).address;
        if (line.stack_pointer - stack_address < size) {
            return os.fault(self.osContext(), .stack_overflow);
        }
        const lowered = alignment.backward(line.stack_pointer - size);
        if (lowered < stack_address) return os.fault(self.osContext(), .stack_overflow);
        line.stack_pointer = lowered;
    }

    /// The `len` bytes `ptr` addresses, in the run's arena (see `Memory.load`).
    fn load(self: *Interpreter, ptr: Pointer, len: u64) Error!Bytes {
        return self.memory.load(self.arena.allocator(), ptr, len);
    }

    /// Loads the value a pointer of type `ptr_ty` addresses. A pointer to a vector element
    /// addresses the whole vector and reads one element of it, and a bit pointer reads its field
    /// from the host integer it addresses, as comptime reads them (see
    /// `comptime_ptr_access.loadComptimePtr`).
    fn loadTyped(self: *Interpreter, pt: PerThread, ptr_ty: Type, ptr: Pointer) Error!Bytes {
        const zcu = pt.zcu;
        const info = ptr_ty.ptrInfo(zcu);
        const elem_ty = ptr_ty.childType(zcu);
        if (info.packed_offset.host_size == 0) return self.load(ptr, elem_ty.abiSize(zcu));
        if (info.flags.vector_index != .none) {
            const vector_ty = try hostVectorType(pt, info);
            const vector = try self.load(ptr, vector_ty.abiSize(zcu));
            return self.elemValue(pt, vector_ty, vector, @backingInt(info.flags.vector_index));
        }
        const buffer = try self.hostBits(pt, info.packed_offset.host_size, ptr);
        const bit_offset = info.packed_offset.bit_offset;
        return self.encode(pt, try Value.readFromPackedMemory(elem_ty, pt, buffer, bit_offset));
    }

    /// The `host_size` bytes of the host integer `ptr` addresses, as comptime packs a host for a
    /// bit pointer's access: the backing integer written out, an undefined one as zero bits (see
    /// `Value.writeToPackedMemory`). The compiler doesn't represent a partly undefined value
    /// (https://github.com/ziglang/zig/issues/19634).
    fn hostBits(self: *Interpreter, pt: PerThread, host_size: u16, ptr: Pointer) Error![]u8 {
        const backing_ty = try pt.intType(.unsigned, host_size * 8);
        const host = try self.load(ptr, host_size);
        const backing_int = try layout.readScalar(self.context(pt), backing_ty, host, 0);
        const buffer = try self.arena.allocator().alloc(u8, host_size);
        @memset(buffer, 0);
        backing_int.writeToPackedMemory(pt.zcu, buffer, 0);
        return buffer;
    }

    /// Loads the value the pointer operand `ptr` addresses (see `loadTyped`).
    fn loadOperand(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        ptr: Air.Inst.Ref,
        frame: []const Bytes,
    ) Error!Bytes {
        const ptr_ty = air.typeOf(ptr, &pt.zcu.intern_pool);
        return self.loadTyped(pt, ptr_ty, try self.pointer(pt, ptr, frame));
    }

    /// Stores through a pointer of type `ptr_ty`. A pointer to a vector element replaces that
    /// element of the vector it addresses, and a bit pointer writes its field into the host integer
    /// it addresses, as comptime stores them (see `comptime_ptr_access.storeComptimePtr`).
    fn storeTyped(
        self: *Interpreter,
        pt: PerThread,
        ptr_ty: Type,
        ptr: Pointer,
        bytes: Bytes,
    ) Error!void {
        const zcu = pt.zcu;
        const arena = self.arena.allocator();
        const info = ptr_ty.ptrInfo(zcu);
        if (info.packed_offset.host_size == 0) return self.memory.store(ptr, bytes);
        const elem_ty = ptr_ty.childType(zcu);
        if (info.flags.vector_index != .none) {
            const vector_ty = try hostVectorType(pt, info);
            const index: u64 = @backingInt(info.flags.vector_index);
            var vector = try self.load(ptr, vector_ty.abiSize(zcu));
            if (elem_ty.toIntern() == .bool_type) {
                // * A `bool` vector's elements are bits, which the compiler places.
                const old = try layout.readScalar(self.context(pt), vector_ty, vector, 0);
                const elems = try arena.alloc(Index, @intCast(vector_ty.vectorLen(zcu)));
                for (elems, 0..) |*elem, elem_index| {
                    elem.* = (try old.elemValue(pt, elem_index)).toIntern();
                }
                const new = try layout.readScalar(self.context(pt), elem_ty, bytes, 0);
                elems[@intCast(index)] = new.toIntern();
                vector = try self.encode(pt, try pt.aggregateValue(vector_ty, elems));
            } else {
                try vector.copy(arena, index * elem_ty.abiSize(zcu), bytes, 0, bytes.data.len);
            }
            return self.memory.store(ptr, vector);
        }
        const host_size = info.packed_offset.host_size;
        const buffer = try self.hostBits(pt, host_size, ptr);
        const value = try layout.readScalar(self.context(pt), elem_ty, bytes, 0);
        value.writeToPackedMemory(zcu, buffer, info.packed_offset.bit_offset);
        const backing_ty = try pt.intType(.unsigned, host_size * 8);
        const backing_int: Value = try .readFromPackedMemory(backing_ty, pt, buffer, 0);
        try self.memory.store(ptr, try self.encode(pt, backing_int));
    }

    /// The vector a pointer to one of its elements addresses: `host_size` elements of the pointee
    /// type. An index past them is illegal behavior, as comptime access rejects it.
    fn hostVectorType(pt: PerThread, info: compiler.InternPool.Key.PtrType) Error!Type {
        if (@backingInt(info.flags.vector_index) >= info.packed_offset.host_size) {
            return error.IllegalBehavior;
        }
        return pt.vectorType(.{ .len = info.packed_offset.host_size, .child = info.child });
    }

    /// A pointer to field `field_index` of what the operand `base` points to, at the offset a
    /// backend gives it (see `codegen.fieldOffset`).
    fn fieldPtr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        base: Air.Inst.Ref,
        field_index: u32,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const ip = &zcu.intern_pool;
        const base_ptr_ty = air.typeOf(base, ip);
        const field_ptr_ty = air.typeOfIndex(inst, ip);
        const offset = compiler.codegen.fieldOffset(base_ptr_ty, field_ptr_ty, field_index, zcu);
        return self.pointerBytes(pt, offsetPointer(try self.pointer(pt, base, frame), offset));
    }

    /// Field `field_index` of an aggregate value: a struct or tuple field at its offset, a union's
    /// payload, or a bitpack field read out of the backing integer by the compiler.
    fn fieldValue(
        self: *Interpreter,
        pt: PerThread,
        aggregate_ty: Type,
        aggregate: Bytes,
        field_index: u32,
    ) Error!Bytes {
        const zcu = pt.zcu;
        if (aggregate_ty.containerLayout(zcu) == .@"bitpack") {
            const value = try layout.readScalar(self.context(pt), aggregate_ty, aggregate, 0);
            return self.encode(pt, try value.fieldValue(pt, field_index));
        }
        if (aggregate_ty.zigTypeTag(zcu) == .@"struct" and
            aggregate_ty.structFieldIsComptime(field_index, zcu))
        {
            return self.encode(pt, (try aggregate_ty.structFieldValueComptime(pt, field_index)).?);
        }
        const field_ty = aggregate_ty.fieldType(field_index, zcu);
        const field_offset = aggregate_ty.structFieldOffset(field_index, zcu);
        return aggregate.slice(self.arena.allocator(), field_offset, field_ty.abiSize(zcu));
    }

    /// Builds an array, vector, struct or tuple from its elements, dispatching on the type as a
    /// backend does (see `codegen.c.airAggregateInit`).
    fn airAggregateInit(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        inst: Air.Inst.Index,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const ip = &zcu.intern_pool;
        const ty_pl = air.instructions.items(.data)[@backingInt(inst)].ty_pl;
        const ty = ty_pl.ty;
        const len: usize = @intCast(ty.arrayLenIp(ip));
        const refs: []const Air.Inst.Ref = @ptrCast(air.extra.items[ty_pl.payload..][0..len]);
        switch (ip.indexToKey(ty.toIntern())) {
            inline .array_type, .vector_type => |info, tag| {
                const elem_ty: Type = .fromInterned(info.child);
                // * A `bool` vector's elements are bits, which the compiler places.
                if (tag == .vector_type and elem_ty.toIntern() == .bool_type) {
                    return self.valueInit(pt, air, ty, refs, frame);
                }

                const arena = self.arena.allocator();
                const elem_size = elem_ty.abiSize(zcu);
                var bytes: Bytes = try .init(arena, ty.abiSize(zcu));
                for (refs, 0..) |ref, index| {
                    const elem = try self.operandBytes(pt, ref, frame);
                    try bytes.copy(arena, index * elem_size, elem, 0, elem.data.len);
                }
                if (tag == .array_type and info.sentinel != .none) {
                    const sentinel = try self.encode(pt, .fromInterned(info.sentinel));
                    try bytes.copy(arena, len * elem_size, sentinel, 0, sentinel.data.len);
                }
                return bytes;
            },
            .struct_type => switch (ip.loadStructType(ty.toIntern()).layout) {
                .auto, .@"extern" => return self.fieldsInit(pt, ty, refs, frame),
                .@"bitpack" => return self.bitpackInit(pt, air, ty, refs, frame),
            },
            .tuple_type => return self.fieldsInit(pt, ty, refs, frame),
            else => return error.MalformedAir,
        }
    }

    /// Builds a struct or tuple from its fields, each at its offset. A comptime field, or one
    /// whose type doesn't have runtime bits, occupies zero bytes.
    fn fieldsInit(
        self: *Interpreter,
        pt: PerThread,
        ty: Type,
        refs: []const Air.Inst.Ref,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        var bytes: Bytes = try .init(self.arena.allocator(), ty.abiSize(zcu));
        for (refs, 0..) |ref, index| {
            if (ty.structFieldIsComptime(index, zcu)) continue;
            if (!ty.fieldType(index, zcu).hasRuntimeBits(zcu)) continue;
            const field = try self.operandBytes(pt, ref, frame);
            const offset = ty.structFieldOffset(index, zcu);
            try bytes.copy(self.arena.allocator(), offset, field, 0, field.data.len);
        }
        return bytes;
    }

    /// Builds a bitpack struct from its fields as `Sema.finishStructInit` folds one: each field's
    /// bits follow the previous field's, an undefined field's as zero bits (see `hostBits`).
    fn bitpackInit(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        ty: Type,
        refs: []const Air.Inst.Ref,
        frame: []const Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const buffer = try self.arena.allocator().alloc(u8, @intCast(@divCeil(ty.bitSize(zcu), 8)));
        @memset(buffer, 0);
        var bit_offset: u64 = 0;
        for (refs) |ref| {
            const field = try self.scalar(pt, air, ref, frame);
            field.writeToPackedMemory(zcu, buffer, @intCast(bit_offset));
            bit_offset += field.typeOf(zcu).bitSize(zcu);
        }
        std.debug.assert(bit_offset == ty.bitSize(zcu));
        return self.encode(pt, try Value.readFromPackedMemory(ty, pt, buffer, 0));
    }

    /// Builds an aggregate as a compiler value from its elements, and writes that value out.
    fn valueInit(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        ty: Type,
        refs: []const Air.Inst.Ref,
        frame: []const Bytes,
    ) Error!Bytes {
        const elems = try self.arena.allocator().alloc(Index, refs.len);
        for (refs, elems) |ref, *elem| elem.* = (try self.scalar(pt, air, ref, frame)).toIntern();
        return self.encode(pt, try pt.aggregateValue(ty, elems));
    }

    /// Element `index` of an array or vector value. A `bool` vector's elements are bits, which the
    /// compiler reads.
    fn elemValue(
        self: *Interpreter,
        pt: PerThread,
        aggregate_ty: Type,
        aggregate: Bytes,
        index: u64,
    ) Error!Bytes {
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
    fn elemPtr(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        base_ty: Type,
        base: Air.Inst.Ref,
        index: Air.Inst.Ref,
        frame: []const Bytes,
    ) Error!Pointer {
        const zcu = pt.zcu;
        const start = try self.indexablePtr(pt, try self.operandBytes(pt, base, frame));
        const elem_size = base_ty.indexableElem(zcu).abiSize(zcu);
        const offset = (try self.scalar(pt, air, index, frame)).toUnsignedInt(zcu) * elem_size;
        return offsetPointer(start, offset);
    }

    /// The pointer to the first element of an indexable operand: a slice's pointer, or the pointer
    /// itself.
    fn indexablePtr(self: *Interpreter, pt: PerThread, bytes: Bytes) Error!Pointer {
        return layout.readPointer(self.context(pt), bytes, 0);
    }

    /// How many elements an indexable operand addresses: a slice's length, or a pointer to an
    /// array's length.
    fn indexableLen(self: *Interpreter, pt: PerThread, ty: Type, bytes: Bytes) Error!u64 {
        const zcu = pt.zcu;
        if (ty.isSlice(zcu)) {
            const usize_ty: Type = .fromInterned(.usize_type);
            const len_offset = layout.pointerSize(zcu);
            const len = try layout.readScalar(self.context(pt), usize_ty, bytes, len_offset);
            if (len.isUndef(zcu)) return error.IllegalBehavior;
            return len.toUnsignedInt(zcu);
        }
        return ty.childType(zcu).arrayLen(zcu);
    }

    /// Reinterprets bytes as `dest_ty`. Types of one size share their bytes, pointers' provenance
    /// included; types of different sizes but one bit size pass through the compiler's fold (see
    /// `Sema.bitCastVal`).
    fn bitCast(
        self: *Interpreter,
        pt: PerThread,
        source_ty: Type,
        bytes: Bytes,
        dest_ty: Type,
    ) Error!Bytes {
        const zcu = pt.zcu;
        if (source_ty.abiSize(zcu) == dest_ty.abiSize(zcu)) return bytes;
        const value = try layout.readScalar(self.context(pt), source_ty, bytes, 0);
        return self.encode(pt, try self.line.?.sema.bitCastVal(value, dest_ty));
    }

    /// The error integer stored in an error union, or null when it is undefined.
    fn errorValue(self: *Interpreter, pt: PerThread, eu_ty: Type, eu: Bytes) Error!?u64 {
        const zcu = pt.zcu;
        const payload_ty = eu_ty.errorUnionPayload(zcu);
        const error_offset = compiler.codegen.errUnionErrorOffset(payload_ty, zcu);
        const error_int_ty = try pt.errorIntType();
        const error_value = try layout.readScalar(self.context(pt), error_int_ty, eu, error_offset);
        if (error_value.isUndef(zcu)) return null;
        return error_value.toUnsignedInt(zcu);
    }

    fn payloadOfErrorUnion(self: *Interpreter, pt: PerThread, eu_ty: Type, eu: Bytes) Error!Bytes {
        const zcu = pt.zcu;
        const payload_ty = eu_ty.errorUnionPayload(zcu);
        const payload_offset = compiler.codegen.errUnionPayloadOffset(payload_ty, zcu);
        return eu.slice(self.arena.allocator(), payload_offset, payload_ty.abiSize(zcu));
    }

    /// An error union of type `eu_ty` made of `error_bytes` and, for the non-error state,
    /// `payload`.
    fn wrapErrorUnion(
        self: *Interpreter,
        pt: PerThread,
        eu_ty: Type,
        error_bytes: Bytes,
        payload: ?Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const arena = self.arena.allocator();
        const payload_ty = eu_ty.errorUnionPayload(zcu);
        var bytes: Bytes = try .init(arena, eu_ty.abiSize(zcu));
        const error_offset = compiler.codegen.errUnionErrorOffset(payload_ty, zcu);
        try bytes.copy(arena, error_offset, error_bytes, 0, error_bytes.data.len);
        if (payload) |payload_bytes| {
            const payload_offset = compiler.codegen.errUnionPayloadOffset(payload_ty, zcu);
            try bytes.copy(arena, payload_offset, payload_bytes, 0, payload_bytes.data.len);
        }
        return bytes;
    }

    /// An optional of type `optional_ty` wrapping `payload`, or null. A pointer-like optional is
    /// its payload, null as zero bytes; any other has a flag byte after its payload (see
    /// `codegen.generateSymbol`).
    fn wrapOptional(
        self: *Interpreter,
        pt: PerThread,
        optional_ty: Type,
        payload: ?Bytes,
    ) Error!Bytes {
        const zcu = pt.zcu;
        const arena = self.arena.allocator();
        const size = optional_ty.abiSize(zcu);
        if (optional_ty.optionalReprIsPayload(zcu)) return payload orelse self.zeroBytes(size);
        const payload_size = optional_ty.optionalChild(zcu).abiSize(zcu);
        var bytes: Bytes = try .init(arena, size);
        if (payload) |payload_bytes| try bytes.copy(arena, 0, payload_bytes, 0, payload_size);
        bytes.data[@intCast(payload_size)] = @intFromBool(payload != null);
        bytes.setDefined(payload_size, 1, true);
        return bytes;
    }

    /// Compares two operands, through their addresses for pointers and the compiler's folds for
    /// anything else (see `compare`).
    fn compareOperands(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        lhs: Air.Inst.Ref,
        rhs: Air.Inst.Ref,
        frame: []const Bytes,
        op: std.math.CompareOperator,
    ) Error!Value {
        const zcu = pt.zcu;
        const ty = air.typeOf(lhs, &zcu.intern_pool);
        if (ty.isPtrAtRuntime(zcu)) {
            const lhs_ptr = try self.pointer(pt, lhs, frame);
            const rhs_ptr = try self.pointer(pt, rhs, frame);
            return .makeBool(std.math.order(lhs_ptr.address, rhs_ptr.address).compare(op));
        }
        if (ty.zigTypeTag(zcu) == .optional) {
            const lhs_bytes = try self.operandBytes(pt, lhs, frame);
            const rhs_bytes = try self.operandBytes(pt, rhs, frame);
            return self.compareOptionals(pt, ty, lhs_bytes, rhs_bytes, op);
        }
        const lhs_value = try self.scalar(pt, air, lhs, frame);
        const rhs_value = try self.scalar(pt, air, rhs, frame);
        return self.compare(pt, lhs_value, rhs_value, ty, op);
    }

    /// Compares two optionals whose payload isn't their representation, as a backend lowers it
    /// (see `codegen.llvm.FuncGen.cmp`): two nulls are equal, a null and a payload are not, and two
    /// payloads compare as the payload type. An undefined null flag gives an undefined result.
    fn compareOptionals(
        self: *Interpreter,
        pt: PerThread,
        optional_ty: Type,
        lhs: Bytes,
        rhs: Bytes,
        op: std.math.CompareOperator,
    ) Error!Value {
        const zcu = pt.zcu;
        // ? Sema allows only equality between optionals.
        std.debug.assert(op == .eq or op == .neq);

        const lhs_is_null =
            layout.optionalIsNull(zcu, optional_ty, lhs, 0) orelse return .undef_bool;
        const rhs_is_null =
            layout.optionalIsNull(zcu, optional_ty, rhs, 0) orelse return .undef_bool;
        if (lhs_is_null or rhs_is_null) {
            return .makeBool((lhs_is_null == rhs_is_null) == (op == .eq));
        }

        const payload_ty = optional_ty.optionalChild(zcu);
        const payload_size = payload_ty.abiSize(zcu);
        const lhs_payload = try lhs.slice(self.arena.allocator(), 0, payload_size);
        const rhs_payload = try rhs.slice(self.arena.allocator(), 0, payload_size);
        const layout_context = self.context(pt);
        if (payload_ty.isPtrAtRuntime(zcu)) {
            const lhs_ptr = try layout.readPointer(layout_context, lhs_payload, 0);
            const rhs_ptr = try layout.readPointer(layout_context, rhs_payload, 0);
            return .makeBool(std.math.order(lhs_ptr.address, rhs_ptr.address).compare(op));
        }
        if (payload_ty.zigTypeTag(zcu) == .optional) {
            return self.compareOptionals(pt, payload_ty, lhs_payload, rhs_payload, op);
        }
        const lhs_value = try layout.readScalar(layout_context, payload_ty, lhs_payload, 0);
        const rhs_value = try layout.readScalar(layout_context, payload_ty, rhs_payload, 0);
        return self.compare(pt, lhs_value, rhs_value, payload_ty, op);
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
        const elem_ty = ty.childType(zcu);
        const rhs_elem_ty = rhs_ty.scalarType(zcu);
        const elems = try self.arena.allocator().alloc(Index, ty.vectorLen(zcu));
        for (elems, 0..) |*elem, index| {
            const lhs_elem = try lhs.elemValue(pt, index);
            const rhs_elem = if (rhs_is_vector) try rhs.elemValue(pt, index) else rhs;
            const result = try self.binaryScalar(pt, tag, elem_ty, rhs_elem_ty, lhs_elem, rhs_elem);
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
                    .add,
                    .add_safe,
                    .add_optimized,
                    .add_wrap,
                    => .{ arith.floatAdd, arith.intAddWithOverflow },
                    .sub,
                    .sub_safe,
                    .sub_optimized,
                    .sub_wrap,
                    => .{ arith.floatSub, arith.intSubWithOverflow },
                    .mul,
                    .mul_safe,
                    .mul_optimized,
                    .mul_wrap,
                    => .{ arith.floatMul, arith.intMulWithOverflow },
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
            .div_trunc,
            .div_trunc_optimized,
            .div_floor,
            .div_floor_optimized,
            .div_ceil,
            .div_ceil_optimized,
            => {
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
                // ! The shift primitives report an amount as wide as the operand as a compile
                // error.
                if (shift_amount >= ty.intInfo(zcu).bits) return error.IllegalBehavior;
                const block = &self.line.?.block;
                switch (tag) {
                    .shl => return arith.intShl(sema, block, ty, lhs, rhs, .unneeded, null),
                    .shl_exact => {
                        const result = try arith.intShlWithOverflow(
                            sema,
                            block,
                            ty,
                            lhs,
                            rhs,
                            .unneeded,
                            true,
                            null,
                        );
                        if (result.overflow) return error.IllegalBehavior;
                        return result.val;
                    },
                    .shr, .shr_exact => {
                        // * Below the operand's bit width, so it fits any `usize`.
                        const shift_bits: usize = @intCast(shift_amount);
                        var lhs_space: Value.BigIntSpace = undefined;
                        const trailing_zeros = lhs.toBigInt(&lhs_space, zcu).ctz(shift_bits);
                        const shifted_out_ones = trailing_zeros < shift_bits;
                        // ! `intShr` reports bits an exact shift loses as a compile error.
                        if (tag == .shr_exact and shifted_out_ones) return error.IllegalBehavior;
                        const op: arith.ShrOp = if (tag == .shr) .shr else .shr_exact;
                        return arith.intShr(
                            sema,
                            block,
                            ty,
                            rhs_ty,
                            lhs,
                            rhs,
                            .unneeded,
                            .unneeded,
                            op,
                            null,
                        );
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
        const ty_pl = air.instructions.items(.data)[@backingInt(inst)].ty_pl;
        const extra = air.extraData(Air.Bin, ty_pl.payload).data;
        const lhs = try self.scalar(pt, air, extra.lhs, frame);
        const rhs = try self.scalar(pt, air, extra.rhs, frame);
        const ty = air.typeOf(extra.lhs, &zcu.intern_pool);
        const tuple_ty = air.typeOfIndex(inst, &zcu.intern_pool);
        if (ty.zigTypeTag(zcu) != .vector) {
            const result = try self.withOverflowScalar(pt, tag, ty, lhs, rhs);
            return pt.aggregateValue(tuple_ty, &.{
                result.wrapped_result.toIntern(),
                result.overflow_bit.toIntern(),
            });
        }

        const len = ty.vectorLen(zcu);
        const elem_ty = ty.childType(zcu);
        const wrapped_results = try self.arena.allocator().alloc(Index, len);
        const overflow_bits = try self.arena.allocator().alloc(Index, len);
        for (wrapped_results, overflow_bits, 0..) |*wrapped_result, *overflow_bit, index| {
            const lhs_elem = try lhs.elemValue(pt, index);
            const rhs_elem = try rhs.elemValue(pt, index);
            const result = try self.withOverflowScalar(pt, tag, elem_ty, lhs_elem, rhs_elem);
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
                // ! The shift primitives report an amount as wide as the operand as a compile
                // error.
                if (rhs.toUnsignedInt(zcu) >= ty.intInfo(zcu).bits) return error.IllegalBehavior;
                const block = &self.line.?.block;
                const result =
                    try arith.intShlWithOverflow(sema, block, ty, lhs, rhs, .unneeded, true, null);
                break :result .{ result.overflow, result.val };
            },
            else => @compileError("not an overflow arithmetic instruction"),
        };
        return .{
            .overflow_bit = if (overflow) .one_u1 else .zero_u1,
            .wrapped_result = wrapped_result,
        };
    }

    /// Applies a unary instruction, element by element for a vector, through the compiler's
    /// comptime folds. An undefined operand gives an undefined result.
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
            .not,
            .abs,
            .clz,
            .ctz,
            .popcount,
            .byte_swap,
            .bit_reverse,
            => .{ data.ty_op.operand, data.ty_op.ty },
            else => .{ data.un_op, air.typeOf(data.un_op, &zcu.intern_pool) },
        };
        const operand_value = try self.scalar(pt, air, operand_ref, frame);
        const operand_ty = air.typeOf(operand_ref, &zcu.intern_pool);
        if (ty.zigTypeTag(zcu) != .vector) {
            return self.unaryScalar(pt, tag, ty, operand_ty, operand_value);
        }

        const elem_ty = ty.childType(zcu);
        const operand_elem_ty = operand_ty.childType(zcu);
        const elems = try self.arena.allocator().alloc(Index, ty.vectorLen(zcu));
        for (elems, 0..) |*elem, index| {
            const operand_elem = try operand_value.elemValue(pt, index);
            const result = try self.unaryScalar(pt, tag, elem_ty, operand_elem_ty, operand_elem);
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
    fn mulAdd(
        self: *Interpreter,
        pt: PerThread,
        ty: Type,
        mulend1: Value,
        mulend2: Value,
        addend: Value,
    ) Error!Value {
        const zcu = pt.zcu;
        if (ty.zigTypeTag(zcu) != .vector) return mulAddScalar(pt, ty, mulend1, mulend2, addend);
        const elem_ty = ty.childType(zcu);
        const elems = try self.arena.allocator().alloc(Index, ty.vectorLen(zcu));
        for (elems, 0..) |*elem, index| {
            const mulend1_elem = try mulend1.elemValue(pt, index);
            const mulend2_elem = try mulend2.elemValue(pt, index);
            const addend_elem = try addend.elemValue(pt, index);
            const result = try mulAddScalar(pt, elem_ty, mulend1_elem, mulend2_elem, addend_elem);
            elem.* = result.toIntern();
        }
        return pt.aggregateValue(ty, elems);
    }

    fn mulAddScalar(
        pt: PerThread,
        ty: Type,
        mulend1: Value,
        mulend2: Value,
        addend: Value,
    ) Error!Value {
        const zcu = pt.zcu;
        if (mulend1.isUndef(zcu) or mulend2.isUndef(zcu) or addend.isUndef(zcu)) {
            return pt.undefValue(ty);
        }
        return Value.mulAddScalar(ty, mulend1, mulend2, addend, pt);
    }

    /// The value `@atomicRmw` stores, as `Sema.zirAtomicRmw` folds it: what `op` makes of the
    /// stored value and the operand. A bitpack struct or union combines as its backing integer, as
    /// the backends run it, where Sema's comptime fold reaches `unreachable`.
    fn atomicRmwValue(
        self: *Interpreter,
        elem_ty: Type,
        stored: Value,
        operand: Value,
        op: std.lang.AtomicRmwOp,
    ) Error!Value {
        const sema = &self.line.?.sema;
        const pt = sema.pt;
        const zcu = pt.zcu;
        if (op == .Xchg) return operand;
        const is_bitpack = switch (elem_ty.zigTypeTag(zcu)) {
            .@"struct", .@"union" => elem_ty.containerLayout(zcu) == .@"bitpack",
            else => false,
        };
        const ty = if (is_bitpack) elem_ty.backingIntType(zcu) else elem_ty;
        const lhs = if (is_bitpack) try bitpackBackingInt(pt, ty, stored) else stored;
        const rhs = if (is_bitpack) try bitpackBackingInt(pt, ty, operand) else operand;
        const result = switch (op) {
            .Xchg => unreachable,
            .Add => try arith.addMaybeWrap(sema, ty, lhs, rhs),
            .Sub => try arith.subMaybeWrap(sema, ty, lhs, rhs),
            .And => try arith.bitwiseBin(sema, ty, lhs, rhs, .@"and"),
            .Nand => try arith.bitwiseBin(sema, ty, lhs, rhs, .nand),
            .Or => try arith.bitwiseBin(sema, ty, lhs, rhs, .@"or"),
            .Xor => try arith.bitwiseBin(sema, ty, lhs, rhs, .xor),
            .Max => Value.numberMax(lhs, rhs, zcu),
            .Min => Value.numberMin(lhs, rhs, zcu),
        };
        if (!is_bitpack) return result;
        if (result.isUndef(zcu)) return pt.undefValue(elem_ty);
        return pt.bitpackValue(elem_ty, result);
    }

    /// The backing integer of `value`, a bitpack struct or union whose backing integer type is
    /// `backing_ty` (see `InternPool.Key.Bitpack`).
    fn bitpackBackingInt(pt: PerThread, backing_ty: Type, value: Value) Error!Value {
        if (value.isUndef(pt.zcu)) return pt.undefValue(backing_ty);
        const key = pt.zcu.intern_pool.indexToKey(value.toIntern());
        return .fromInterned(key.@"bitpack".backing_int_val);
    }

    /// `@reduce` of the vector `operand_value`, of type `operand_ty`, as `Sema.zirReduce` folds it:
    /// the elements combined in order, integer sums and products wrapping.
    fn reduceValue(
        self: *Interpreter,
        pt: PerThread,
        operand_value: Value,
        operand_ty: Type,
        op: std.lang.ReduceOp,
    ) Error!Value {
        const sema = &self.line.?.sema;
        const zcu = pt.zcu;
        const scalar_ty = operand_ty.childType(zcu);
        const vector_len = operand_ty.vectorLen(zcu);
        // ? Sema rejects `@reduce` of an empty vector.
        std.debug.assert(vector_len > 0);
        if (operand_value.isUndef(zcu)) return pt.undefValue(scalar_ty);

        var accumulated = try operand_value.elemValue(pt, 0);
        for (1..vector_len) |index| {
            const elem = try operand_value.elemValue(pt, index);
            accumulated = switch (op) {
                .And => try arith.bitwiseBin(sema, scalar_ty, accumulated, elem, .@"and"),
                .Or => try arith.bitwiseBin(sema, scalar_ty, accumulated, elem, .@"or"),
                .Xor => try arith.bitwiseBin(sema, scalar_ty, accumulated, elem, .xor),
                .Min => Value.numberMin(accumulated, elem, zcu),
                .Max => Value.numberMax(accumulated, elem, zcu),
                .Add => try arith.addMaybeWrap(sema, scalar_ty, accumulated, elem),
                .Mul => try arith.mulMaybeWrap(sema, scalar_ty, accumulated, elem),
            };
        }
        return accumulated;
    }

    /// The integer a float truncates to, element by element for a vector, as `Sema.intFromFloat`
    /// folds `@intFromFloat`. A NaN, an infinity, or a value outside the integer's range panics for
    /// a `*_safe` instruction and is illegal behavior otherwise.
    fn intFromFloat(
        self: *Interpreter,
        pt: PerThread,
        operand_value: Value,
        dest_ty: Type,
        comptime tag: Air.Inst.Tag,
    ) Error!Value {
        const zcu = pt.zcu;
        if (dest_ty.zigTypeTag(zcu) != .vector) {
            return self.intFromFloatScalar(pt, operand_value, dest_ty, tag);
        }
        const elem_ty = dest_ty.childType(zcu);
        const elems = try self.arena.allocator().alloc(Index, dest_ty.vectorLen(zcu));
        for (elems, 0..) |*elem, index| {
            const operand_elem = try operand_value.elemValue(pt, index);
            elem.* = (try self.intFromFloatScalar(pt, operand_elem, elem_ty, tag)).toIntern();
        }
        return pt.aggregateValue(dest_ty, elems);
    }

    fn intFromFloatScalar(
        self: *Interpreter,
        pt: PerThread,
        operand_value: Value,
        int_ty: Type,
        comptime tag: Air.Inst.Tag,
    ) Error!Value {
        const zcu = pt.zcu;
        if (operand_value.isUndef(zcu)) return pt.undefValue(int_ty);

        const float = operand_value.toFloat(f128, zcu);
        if (!std.math.isNan(float) and !std.math.isInf(float)) {
            const limbs_len = std.math.big.int.calcLimbLen(float);
            var big_int: std.math.big.int.Mutable = .{
                .limbs = try self.arena.allocator().alloc(std.math.big.Limb, limbs_len),
                .len = undefined,
                .positive = undefined,
            };
            // ? Truncating takes the integer part, whatever the fraction.
            _ = big_int.setFloat(float, .trunc);
            const int_info = int_ty.intInfo(zcu);
            if (big_int.toConst().fitsInTwosComp(int_info.signedness, int_info.bits)) {
                return pt.intValue_big(int_ty, big_int.toConst());
            }
        }
        return switch (tag) {
            .int_from_float_safe,
            .int_from_float_optimized_safe,
            => try self.safetyPanic(pt, .integer_part_out_of_bounds),
            .int_from_float, .int_from_float_optimized => error.IllegalBehavior,
            else => @compileError("not an int-from-float instruction"),
        };
    }

    /// The float an integer converts to, element by element for a vector, as `Sema.zirFloatFromInt`
    /// folds `@floatFromInt`.
    fn floatFromInt(
        self: *Interpreter,
        pt: PerThread,
        operand_value: Value,
        dest_ty: Type,
    ) Error!Value {
        const zcu = pt.zcu;
        if (dest_ty.zigTypeTag(zcu) != .vector) {
            return floatFromIntScalar(pt, operand_value, dest_ty);
        }
        const elems = try self.arena.allocator().alloc(Index, dest_ty.vectorLen(zcu));
        for (elems, 0..) |*elem, index| {
            const operand_elem = try operand_value.elemValue(pt, index);
            elem.* = (try floatFromIntScalar(pt, operand_elem, dest_ty.childType(zcu))).toIntern();
        }
        return pt.aggregateValue(dest_ty, elems);
    }

    /// An integer as a float, as `Sema.zirFloatFromInt` folds it: through `f128`, which rounds an
    /// integer of more than 113 significant bits twice, where compiled code rounds once.
    fn floatFromIntScalar(pt: PerThread, operand_value: Value, float_ty: Type) Error!Value {
        if (operand_value.isUndef(pt.zcu)) return pt.undefValue(float_ty);
        return pt.floatValue(float_ty, operand_value.toFloat(f128, pt.zcu));
    }

    /// An error's value: its position in the compilation's global error set, counting from 1, as
    /// `Sema.zirIntFromError` folds `@intFromError`.
    fn intFromError(pt: PerThread, operand_value: Value, int_ty: Type) Error!Value {
        const zcu = pt.zcu;
        if (operand_value.isUndef(zcu)) return pt.undefValue(int_ty);
        const err_name = zcu.intern_pool.indexToKey(operand_value.toIntern()).err.name;
        return pt.intValue(int_ty, try pt.getErrorValue(err_name));
    }

    /// The name of an enum tag, as `Sema.zirTagName` folds `@tagName` (see `nameSlice`). A tag
    /// without a name is illegal behavior.
    fn tagName(
        self: *Interpreter,
        pt: PerThread,
        operand_value: Value,
        slice_ty: Type,
    ) Error!Value {
        const zcu = pt.zcu;
        if (operand_value.isUndef(zcu)) return pt.undefValue(slice_ty);
        const enum_ty = operand_value.typeOf(zcu);
        const field_index =
            enum_ty.enumTagFieldIndex(operand_value, zcu) orelse return error.IllegalBehavior;
        return self.nameSlice(pt, enum_ty.enumFieldName(field_index, zcu), slice_ty);
    }

    /// The name of an error, as `Sema.zirErrorName` folds `@errorName` (see `nameSlice`).
    fn errorName(
        self: *Interpreter,
        pt: PerThread,
        operand_value: Value,
        slice_ty: Type,
    ) Error!Value {
        const zcu = pt.zcu;
        if (operand_value.isUndef(zcu)) return pt.undefValue(slice_ty);
        const name = zcu.intern_pool.indexToKey(operand_value.toIntern()).err.name;
        return self.nameSlice(pt, name, slice_ty);
    }

    /// `name` as a string literal (see `Sema.addStrLit`) sliced to the `[:0]const u8` a name
    /// builtin gives.
    fn nameSlice(
        self: *Interpreter,
        pt: PerThread,
        name: compiler.InternPool.NullTerminatedString,
        slice_ty: Type,
    ) Error!Value {
        const zcu = pt.zcu;
        const len = name.length(&zcu.intern_pool);
        const string_literal = try self.line.?.sema.addStrLit(name.toString(), len);
        const array_ptr: Value = .fromInterned(string_literal.toInterned().?);
        return .fromInterned(try pt.intern(.{ .slice = .{
            .ty = slice_ty.toIntern(),
            .ptr = (try pt.getCoerced(array_ptr, slice_ty.slicePtrFieldType(zcu))).toIntern(),
            .len = (try pt.intValue(.fromInterned(.usize_type), len)).toIntern(),
        } }));
    }

    /// The error whose value is the integer (see `intFromError`), as `Sema.zirErrorFromInt` folds
    /// `@errorFromInt`. Zero, or an integer past the global error set's last error, is illegal
    /// behavior; runtime safety checks both before this instruction, with `cmp_neq` and
    /// `cmp_lte_errors_len`.
    fn errorFromInt(pt: PerThread, operand_value: Value, error_ty: Type) Error!Value {
        if (operand_value.isUndef(pt.zcu)) return pt.undefValue(error_ty);
        const error_value = operand_value.toUnsignedInt(pt.zcu);
        const name = layout.errorName(pt, error_value) orelse return error.IllegalBehavior;
        const error_key: compiler.InternPool.Key.Error =
            .{ .ty = error_ty.toIntern(), .name = name };
        return .fromInterned(try pt.intern(.{ .err = error_key }));
    }

    /// The body of the case `operand_value` selects in a `switch_br` or `loop_switch_br`: the
    /// first case with an item equal to it or a range containing it, or the else body. Switching
    /// on an undefined operand is illegal behavior.
    fn switchCase(
        self: *Interpreter,
        pt: PerThread,
        air: *const Air,
        sw: Air.UnwrappedSwitch,
        operand_value: Value,
        frame: []const Bytes,
    ) Error![]const Air.Inst.Index {
        const zcu = pt.zcu;
        if (operand_value.isUndef(zcu)) return error.IllegalBehavior;
        var it = sw.iterateCases();
        while (it.next()) |case| {
            for (case.items) |item| {
                const item_value = try self.scalar(pt, air, item, frame);
                if (item_value.toIntern() == operand_value.toIntern()) return case.body;
            }
            for (case.ranges) |range| {
                const low = try self.scalar(pt, air, range[0], frame);
                const high = try self.scalar(pt, air, range[1], frame);
                if (operand_value.order(low, zcu).compare(.gte) and
                    operand_value.order(high, zcu).compare(.lte)) return case.body;
            }
        }
        return it.elseBody();
    }

    /// Runs the panic function Sema prepared for a failed safety check, as a backend calls it where
    /// an instruction carries its own check (see `Air.Legalize`). The function doesn't return: the
    /// panic handler ends the process, which stops the run.
    fn safetyPanic(
        self: *Interpreter,
        pt: PerThread,
        id: compiler.Zcu.SimplePanicId,
    ) Error!noreturn {
        const zcu = pt.zcu;
        const panic_func = zcu.std_lang_decl_values.get(id.toStdLangDecl());
        const func = zcu.intern_pool.unwrapCoercedFunc(panic_func);
        _ = try self.runFunc(pt, func, &.{});
        return error.MalformedAir;
    }

    /// An integer as a value of a destination integer or enum type, element by element for a
    /// vector, as `@intCast` and `@enumFromInt` fold. A value outside the destination's range, or
    /// one that isn't the value of any tag in an exhaustive enum, panics for `int_cast_safe` (see
    /// `Air.Legalize.safeIntcastBlockPayload`) and is illegal behavior for `int_cast`.
    fn intCast(
        self: *Interpreter,
        pt: PerThread,
        val: Value,
        dest_ty: Type,
        comptime tag: Air.Inst.Tag,
    ) Error!Value {
        const zcu = pt.zcu;
        if (dest_ty.zigTypeTag(zcu) != .vector) return self.intCastScalar(pt, val, dest_ty, tag);
        const elem_ty = dest_ty.childType(zcu);
        const elems = try self.arena.allocator().alloc(Index, dest_ty.vectorLen(zcu));
        for (elems, 0..) |*elem, index| {
            const val_elem = try val.elemValue(pt, index);
            elem.* = (try self.intCastScalar(pt, val_elem, elem_ty, tag)).toIntern();
        }
        return pt.aggregateValue(dest_ty, elems);
    }

    fn intCastScalar(
        self: *Interpreter,
        pt: PerThread,
        val: Value,
        dest_ty: Type,
        comptime tag: Air.Inst.Tag,
    ) Error!Value {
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
        const panic_id: compiler.Zcu.SimplePanicId =
            if (is_enum) .invalid_enum_value else .integer_out_of_bounds;
        return switch (tag) {
            .int_cast_safe => try self.safetyPanic(pt, panic_id),
            .int_cast => error.IllegalBehavior,
            else => @compileError("not an integer cast instruction"),
        };
    }

    /// Compares two operands of type `ty`, element by element for vectors, as the compiler folds a
    /// comparison (see `Sema.cmpSelf`): an undefined operand, or element, gives an undefined
    /// result.
    fn compare(
        self: *Interpreter,
        pt: PerThread,
        lhs: Value,
        rhs: Value,
        ty: Type,
        op: std.math.CompareOperator,
    ) Error!Value {
        const zcu = pt.zcu;
        const sema = &self.line.?.sema;
        const comparisons = compiler.Sema.public;
        if (ty.zigTypeTag(zcu) == .vector) return comparisons.compareVector(sema, lhs, op, rhs, ty);
        if (lhs.isUndef(zcu) or rhs.isUndef(zcu)) return .undef_bool;
        return .makeBool(try comparisons.compareScalar(sema, lhs, op, rhs, ty));
    }
};

/// Whether `val` is legal for its type: true for every type but an exhaustive enum, and for an
/// exhaustive enum only when `val` is the value of one of its tags, as `is_named_enum_value`
/// reports.
fn hasEnumName(pt: PerThread, val: Value) bool {
    const zcu = pt.zcu;
    const ty = val.typeOf(zcu);
    if (ty.zigTypeTag(zcu) != .@"enum" or ty.isNonexhaustiveEnum(zcu)) return true;
    return ty.enumTagFieldIndex(val, zcu) != null;
}

/// How a value sits in a word (see `Interpreter.word`): its size in bytes, and the bits of those
/// that carry it.
const WordInfo = struct {
    size: usize,
    bits: u7,
    signedness: std.lang.Signedness,

    /// `raw` truncated to the value's bits, and sign-extended when they are signed.
    fn extend(info: WordInfo, raw: u64) u64 {
        // ? Shifting the bits above the value's out and back truncates the word, and an arithmetic
        // shift back sign-extends it.
        const shift: u6 = @intCast((64 - info.bits) % 64);
        return switch (info.signedness) {
            .signed => @bitCast(@as(i64, @bitCast(raw << shift)) >> shift),
            .unsigned => (raw << shift) >> shift,
        };
    }
};

/// How a value of type `ty` sits in a word: an integer, a bool, a pointer, an enum or a bitpack
/// container of at most 8 bytes, by its backing integer. Returns null for any other type.
fn wordInfo(zcu: *const compiler.Zcu, ty: Type) ?WordInfo {
    const size = ty.abiSize(zcu);
    if (size == 0 or size > 8) return null;
    if (ty.isPtrAtRuntime(zcu)) {
        return .{ .size = @intCast(size), .bits = @intCast(size * 8), .signedness = .unsigned };
    }

    const int_ty: Type = switch (ty.zigTypeTag(zcu)) {
        .int => ty,
        .bool => return .{ .size = @intCast(size), .bits = 1, .signedness = .unsigned },
        .@"enum" => ty.backingIntType(zcu),
        .@"struct", .@"union" => switch (ty.containerLayout(zcu)) {
            .@"bitpack" => ty.backingIntType(zcu),
            .auto, .@"extern" => return null,
        },
        else => return null,
    };
    const info = int_ty.intInfo(zcu);
    return .{ .size = @intCast(size), .bits = @intCast(info.bits), .signedness = info.signedness };
}

/// Whether two runs of bytes have the same defined bits.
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
