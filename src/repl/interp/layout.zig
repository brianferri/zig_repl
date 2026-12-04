//! Compiler values and the bytes memory stores them as, in the layout the backend gives them (see
//! `codegen.generateSymbol`), so interpreted code reads and writes memory as compiled code does.
//!
//! The compiler writes and reads each scalar and each type of well-defined layout
//! (`Value.writeToMemory`, `Value.readIntFromMemory`, `Value.readFromPackedMemory`). This file
//! adds what those leave out: the walk over the other composite types, placing each part where
//! the compiler's layout queries put it, and pointers, which memory stores as an address together
//! with the allocation it points into (see `Memory`).

const std = @import("std");
const compiler = @import("compiler");
const arch = @import("arch.zig");
const Memory = @import("Memory.zig");
const Body = @import("Body.zig");

const InternPool = compiler.InternPool;
const PerThread = compiler.Zcu.PerThread;
const Type = compiler.Type;
const Value = compiler.Value;
const Bytes = Memory.Bytes;
const assert = std.debug.assert;

pub const Error = compiler.Zcu.CompileError || error{
    /// A global's or constant's declaration failed analysis on its first use.
    AnalysisFail,
    /// An access outside an allocation or through a freed one, or bytes that aren't a valid value
    /// of their type.
    IllegalBehavior,
    /// A value of a comptime-only kind, such as a type.
    MalformedAir,
    /// A result reaches a local whose final value points back into itself, which can't be the
    /// value of an anon decl (see `Sema.zirMakePtrConst`).
    SelfReferentialLocal,
};

pub const Context = struct {
    pt: PerThread,
    memory: *Memory,
    /// Allocates the bytes a run computes, which are freed when the run ends.
    arena: std.mem.Allocator,
    /// The captured bodies, whose instructions a function's code spans (see `namedAllocation`).
    bodies: *const Body.Map,
};

/// The width of an address on the target, in bytes.
pub fn pointerSize(zcu: *const compiler.Zcu) u64 {
    return @divExact(zcu.getTarget().ptrBitWidth(), 8);
}

/// `value` as a new run of bytes of its type's size.
pub fn encode(context: Context, value: Value) Error!Bytes {
    const size = value.typeOf(context.pt.zcu).abiSize(context.pt.zcu);
    var bytes: Bytes = try .init(context.arena, size);
    try write(context, context.arena, &bytes, 0, value);
    return bytes;
}

/// Writes `value` at `offset` of `bytes`, which `allocator` owns. Padding stays undefined.
pub fn write(
    context: Context,
    allocator: std.mem.Allocator,
    bytes: *Bytes,
    offset: u64,
    value: Value,
) Error!void {
    const pt = context.pt;
    const zcu = pt.zcu;
    const ip = &zcu.intern_pool;
    const ty = value.typeOf(zcu);
    const size = ty.abiSize(zcu);
    bytes.clearProvenance(offset, size);
    if (value.isUndef(zcu)) return bytes.setDefined(offset, size, false);

    switch (ip.indexToKey(value.toIntern())) {
        .ptr => |ptr| if (ptr.base_addr != .int) {
            return writePointer(context, allocator, bytes, offset, try pointerOf(context, value));
        },
        .slice => |slice| {
            try write(context, allocator, bytes, offset, .fromInterned(slice.ptr));
            const len_offset = offset + pointerSize(zcu);
            try write(context, allocator, bytes, len_offset, .fromInterned(slice.len));
            return;
        },
        .opt => |opt| {
            if (ty.optionalReprIsPayload(zcu)) {
                if (opt.val != .none) {
                    return write(context, allocator, bytes, offset, .fromInterned(opt.val));
                }
                // * A null pointer-like optional is all zero bytes (see `codegen.generateSymbol`).
                @memset(bytes.data[@intCast(offset)..][0..@intCast(size)], 0);
                return bytes.setDefined(offset, size, true);
            }
            const payload_ty = ty.optionalChild(zcu);
            const payload_size = payload_ty.abiSize(zcu);
            bytes.setDefined(offset, size, false);
            if (opt.val != .none) {
                try write(context, allocator, bytes, offset, .fromInterned(opt.val));
            }
            bytes.data[@intCast(offset + payload_size)] = @intFromBool(opt.val != .none);
            bytes.setDefined(offset + payload_size, 1, true);
            return;
        },
        .error_union => |error_union| {
            const payload_ty = ty.errorUnionPayload(zcu);
            const error_value: u64 = switch (error_union.val) {
                .err_name => |name| try pt.getErrorValue(name),
                .payload => 0,
            };
            bytes.setDefined(offset, size, false);
            const error_offset = compiler.codegen.errUnionErrorOffset(payload_ty, zcu);
            const error_int = try pt.intValue(try pt.errorIntType(), error_value);
            try write(context, allocator, bytes, offset + error_offset, error_int);
            switch (error_union.val) {
                .payload => |payload| {
                    const payload_offset = compiler.codegen.errUnionPayloadOffset(payload_ty, zcu);
                    const payload_value: Value = .fromInterned(payload);
                    try write(context, allocator, bytes, offset + payload_offset, payload_value);
                },
                .err_name => {},
            }
            return;
        },
        .aggregate => |aggregate| switch (ty.zigTypeTag(zcu)) {
            .@"struct" => if (ty.containerLayout(zcu) != .@"bitpack") {
                bytes.setDefined(offset, size, false);
                for (0..ty.structFieldCount(zcu)) |field_index| {
                    const field_ty = ty.fieldType(field_index, zcu);
                    if (ty.structFieldIsComptime(field_index, zcu)) continue;
                    if (!field_ty.hasRuntimeBits(zcu)) continue;
                    const field_value = try aggregateElem(pt, aggregate, field_ty, field_index);
                    const field_offset = offset + ty.structFieldOffset(field_index, zcu);
                    try write(context, allocator, bytes, field_offset, field_value);
                }
                return;
            },
            .array, .vector => {
                const elem_ty = ty.childType(zcu);
                const is_bool_vector =
                    ty.zigTypeTag(zcu) == .vector and elem_ty.toIntern() == .bool_type;
                if (is_bool_vector and vectorBoolBitpacked(zcu, ty)) {
                    const buffer = bytes.data[@intCast(offset)..][0..@intCast(size)];
                    @memset(buffer, 0);
                    value.writeToPackedMemory(zcu, buffer, 0);
                    return bytes.setDefined(offset, size, true);
                }
                bytes.setDefined(offset, size, false);
                const elem_size = elem_ty.abiSize(zcu);
                const len = ty.arrayLenIncludingSentinel(zcu);
                for (0..@intCast(len)) |index| {
                    const elem_value = if (index == ty.arrayLen(zcu))
                        ty.sentinel(zcu).?
                    else
                        try aggregateElem(pt, aggregate, elem_ty, index);
                    try write(context, allocator, bytes, offset + index * elem_size, elem_value);
                }
                return;
            },
            else => {},
        },
        .un => |un| if (ty.containerLayout(zcu) != .@"bitpack") {
            const layout = ty.unionGetLayout(zcu);
            bytes.setDefined(offset, size, false);
            if (layout.tag_size > 0) {
                const tag_offset = offset + layout.tagOffset();
                try write(context, allocator, bytes, tag_offset, .fromInterned(un.tag));
            }
            const payload_value: Value = .fromInterned(un.val);
            if (layout.payload_size > 0 and payload_value.typeOf(zcu).hasRuntimeBits(zcu)) {
                const payload_offset = offset + ty.structFieldOffset(0, zcu);
                try write(context, allocator, bytes, payload_offset, payload_value);
            }
            return;
        },
        .func, .@"extern", .enum_literal => return error.MalformedAir,
        else => {},
    }

    // * Every remaining value has a well-defined layout, which the compiler writes itself.
    const buffer = bytes.data[@intCast(offset)..][0..@intCast(size)];
    value.writeToMemory(zcu, buffer) catch |err| switch (err) {
        error.OutOfMemory => return error.OutOfMemory,
        error.ReinterpretDeclRef, error.IllDefinedMemoryLayout => return error.MalformedAir,
    };
    bytes.setDefined(offset, size, true);
}

/// Element `index` of an aggregate's storage, as a value of `elem_ty`.
fn aggregateElem(
    pt: PerThread,
    aggregate: InternPool.Key.Aggregate,
    elem_ty: Type,
    index: usize,
) Error!Value {
    return switch (aggregate.storage) {
        .bytes => |bytes| pt.intValue(elem_ty, bytes.at(index, &pt.zcu.intern_pool)),
        .elems => |elems| .fromInterned(elems[index]),
        .repeated_elem => |elem| .fromInterned(elem),
    };
}

/// Stores `pointer`: its address, as an integer of the target's address width, and its
/// provenance.
pub fn writePointer(
    context: Context,
    allocator: std.mem.Allocator,
    bytes: *Bytes,
    offset: u64,
    pointer: Memory.Pointer,
) Error!void {
    const pt = context.pt;
    const size = pointerSize(pt.zcu);
    const address = try pt.intValue(.fromInterned(.usize_type), pointer.address);
    const buffer = bytes.data[@intCast(offset)..][0..@intCast(size)];
    address.writeToMemory(pt.zcu, buffer) catch |err| switch (err) {
        error.OutOfMemory => return error.OutOfMemory,
        error.ReinterpretDeclRef, error.IllDefinedMemoryLayout => unreachable,
    };
    bytes.setDefined(offset, size, true);
    bytes.clearProvenance(offset, size);
    if (pointer.allocation) |id| try bytes.provenance.put(allocator, offset, id);
}

/// The pointer stored at `offset`. Reading a pointer from undefined bytes is illegal behavior;
/// an address written as an integer reads as a pointer resolved by address.
pub fn readPointer(context: Context, bytes: Bytes, offset: u64) Error!Memory.Pointer {
    const pt = context.pt;
    const size = pointerSize(pt.zcu);
    if (!bytes.isDefined(offset, size)) return error.IllegalBehavior;
    const buffer = bytes.data[@intCast(offset)..][0..@intCast(size)];
    const usize_ty: Type = .fromInterned(.usize_type);
    const address = try Value.readIntFromMemory(usize_ty, pt, buffer, context.arena);
    return .{
        .allocation = bytes.provenance.get(offset),
        .address = address.toUnsignedInt(pt.zcu),
    };
}

/// The pointer a compiler pointer constant stands for: its base's allocation (see
/// `namedAllocation`) and the address its derivation reaches, as the backend lowers a pointer
/// constant (see `codegen.lowerPtr`).
pub fn pointerOf(context: Context, ptr_value: Value) Error!Memory.Pointer {
    const zcu = context.pt.zcu;
    const ip = &zcu.intern_pool;
    var offset: u64 = 0;
    var current = ptr_value.toIntern();
    while (true) {
        const ptr = ip.indexToKey(current).ptr;
        offset += ptr.byte_offset;
        const named: Memory.Origin.Named = switch (ptr.base_addr) {
            .int => return .{ .allocation = null, .address = offset },
            .nav => |nav| .{ .nav = nav },
            .uav => |uav| .{ .uav = uav.val },
            .comptime_field => |field_value| .{ .comptime_field = field_value },
            .eu_payload => |eu_ptr| {
                const eu_ty = Value.fromInterned(eu_ptr).typeOf(zcu).childType(zcu);
                const payload_ty = eu_ty.errorUnionPayload(zcu);
                offset += compiler.codegen.errUnionPayloadOffset(payload_ty, zcu);
                current = eu_ptr;
                continue;
            },
            .opt_payload => |opt_ptr| {
                current = opt_ptr;
                continue;
            },
            .field => |field| {
                const base_ptr_ty = Value.fromInterned(field.base).typeOf(zcu);
                const field_ptr_ty: Type = .fromInterned(ptr.ty);
                offset += switch (base_ptr_ty.childType(zcu).zigTypeTag(zcu)) {
                    .pointer => switch (field.index) {
                        Value.slice_ptr_index => 0,
                        Value.slice_len_index => pointerSize(zcu),
                        else => return error.MalformedAir,
                    },
                    else => compiler.codegen.fieldOffset(
                        base_ptr_ty,
                        field_ptr_ty,
                        @intCast(field.index),
                        zcu,
                    ),
                };
                current = field.base;
                continue;
            },
            .arr_elem => |arr_elem| {
                const array_ty = Value.fromInterned(arr_elem.base).typeOf(zcu).childType(zcu);
                offset += array_ty.abiSize(zcu) * arr_elem.index;
                current = arr_elem.base;
                continue;
            },
            // ! The interpreter stores its locals in its own memory, so a constant never points
            // into a comptime allocation.
            .comptime_alloc => return error.MalformedAir,
        };
        // ? An architecture may address functions apart from memory, as wasm's function table does
        // (see `arch.Architecture.functionAddress`).
        if (arch.current.functionAddress) |functionAddress| if (named == .nav) {
            if (try navFunction(context.pt, named.nav)) |func| {
                const address = try functionAddress(context.memory, func);
                return .{ .allocation = null, .address = address + offset };
            }
        };
        const id = try namedAllocation(context, named);
        return .{ .allocation = id, .address = context.memory.get(id).address + offset };
    }
}

/// The allocation that stores a global, a constant, or a function's code, made and filled on its
/// first use. A container-level `var` is a global; a `const`, an anon decl or a comptime field is
/// a read-only constant.
pub fn namedAllocation(context: Context, named: Memory.Origin.Named) Error!Memory.Allocation.Id {
    const pt = context.pt;
    const zcu = pt.zcu;
    const ip = &zcu.intern_pool;
    const memory = context.memory;
    if (memory.named.get(named)) |id| return id;

    const value: Value, const origin: Memory.Origin, const alignment: InternPool.Alignment =
        switch (named) {
            .nav => |nav| nav: {
                if (try navFunction(pt, nav)) |func| {
                    return namedAllocation(context, .{ .function = func });
                }
                const resolved = ip.getNav(nav).resolved.?;
                const resolved_value: Value = .fromInterned(resolved.value);
                const nav_origin: Memory.Origin = if (resolved.@"const")
                    .{ .constant = .{ .nav = nav } }
                else
                    .{ .global = nav };
                break :nav .{ resolved_value, nav_origin, zcu.navAlignment(nav) };
            },
            .uav => |uav| uav: {
                const uav_value: Value = .fromInterned(uav);
                const uav_ty = uav_value.typeOf(zcu);
                const orig_ty = (try pt.singleConstPtrType(uav_ty)).toIntern();
                const uav_origin: Memory.Origin =
                    .{ .constant = .{ .uav = .{ .val = uav, .orig_ty = orig_ty } } };
                break :uav .{ uav_value, uav_origin, uav_ty.abiAlignment(zcu) };
            },
            .comptime_field => |field_value| field: {
                const field_ty = Value.fromInterned(field_value).typeOf(zcu);
                const field_origin: Memory.Origin =
                    .{ .constant = .{ .comptime_field = field_value } };
                const field_alignment = field_ty.abiAlignment(zcu);
                break :field .{ .fromInterned(field_value), field_origin, field_alignment };
            },
            .function => |func| {
                // ? A function's code spans a byte per instruction of its body, so a return
                // address into it names the call it returns to (see `Interpreter.codeAddress`). An
                // extern's body lives outside the program, so its code spans zero bytes.
                const body = context.bodies.get(func);
                const code_len = if (body) |captured| captured.air.instructions.len else 0;
                const owner_nav = switch (ip.indexToKey(func)) {
                    .func => |info| info.owner_nav,
                    .@"extern" => |info| info.owner_nav,
                    else => unreachable,
                };
                const code_alignment = functionAlignment(zcu, owner_nav);
                const id = try memory.allocate(.{ .function = func }, code_len, code_alignment);
                try memory.named.put(memory.gpa, named, id);
                return id;
            },
        };
    const ty = value.typeOf(zcu);
    const size = ty.abiSize(zcu);
    const id = try memory.allocate(origin, size, alignment);
    // * Recorded before the contents are written, so a constant that points to itself finds it.
    try memory.named.put(memory.gpa, named, id);

    // ! Writing may allocate further constants, which can move the allocation table, so the
    // contents are built apart and moved in after.
    var contents: Bytes = try .init(memory.gpa, size);
    errdefer contents.deinit(memory.gpa);
    try write(context, memory.gpa, &contents, 0, value);
    const allocation = memory.get(id);
    allocation.bytes.deinit(memory.gpa);
    allocation.bytes = contents;
    return id;
}

/// The alignment of the code of the function `nav_index`, as the target's linker places it. A
/// wasm function lives outside linear memory, so its code takes the alignment the frontend gives a
/// function (see `Zcu.navAlignment`). The ELF and COFF linkers give a declared alignment, raised
/// to the target's minimum, or else the default for the module's optimize mode, which ELF also
/// raises to the function type's ABI alignment (see `link.Elf.ZigObject.updateNavCode`,
/// `link.Elf2.navMapIndex` and `link.Coff.updateFuncInner`).
fn functionAlignment(zcu: *compiler.Zcu, nav_index: InternPool.Nav.Index) InternPool.Alignment {
    const object_format = zcu.getTarget().ofmt;
    if (object_format == .wasm) return zcu.navAlignment(nav_index);

    const nav = zcu.intern_pool.getNav(nav_index);
    const mod = zcu.navFileScope(nav_index).mod.?;
    const target = &mod.resolved_target.result;
    const declared = nav.resolved.?.@"align";
    if (declared != .none) return declared.maxStrict(compiler.target.minFunctionAlignment(target));

    const default = switch (mod.optimize_mode) {
        .debug, .safe, .fast => compiler.target.defaultFunctionAlignment(target),
        .small => compiler.target.minFunctionAlignment(target),
    };
    return switch (object_format) {
        .elf => default.maxStrict(Type.fromInterned(nav.resolved.?.type).abiAlignment(zcu)),
        .coff => default,
        // ? A session's target is the host (see `Session.standUp`), and the hosts are Linux,
        // WASI and Windows.
        else => unreachable,
    };
}

/// Whether the `bool` vector type `ty` stores its elements as bits. Its size, as `Type.abiSize`
/// gives it for the backend, decides: below a byte per element, the elements are bits. A
/// one-element vector reads the same either way.
fn vectorBoolBitpacked(zcu: *compiler.Zcu, ty: Type) bool {
    return ty.abiSize(zcu) < ty.vectorLen(zcu);
}

/// The locals a result read back points into, each with the anon decl whose value is the local's
/// final value, or null while that local is being read (see `read`).
pub const Promoted = std.AutoHashMapUnmanaged(Memory.Allocation.Id, ?InternPool.Index);

/// Reads the value of type `ty` at `offset` back as a compiler value, for a result that outlives
/// the run. A pointer reads back by what its allocation stores: a constant at its base, a global
/// as its declaration, a function as its owner declaration, and a live local as an anon decl
/// whose value is the local's final value, as `Sema.zirMakePtrConst` promotes a finished local. A
/// pointer whose allocation is freed, or that points outside every allocation, reads back as its
/// address.
pub fn read(
    context: Context,
    promoted: *Promoted,
    ty: Type,
    bytes: Bytes,
    offset: u64,
) Error!Value {
    const pt = context.pt;
    const zcu = pt.zcu;
    const size = ty.abiSize(zcu);
    switch (ty.zigTypeTag(zcu)) {
        .pointer => {
            if (ty.isSlice(zcu)) {
                if (!bytes.isDefined(offset, size)) return pt.undefValue(ty);
                const ptr = try read(context, promoted, ty.slicePtrFieldType(zcu), bytes, offset);
                const usize_ty: Type = .fromInterned(.usize_type);
                const len = try readScalar(context, usize_ty, bytes, offset + pointerSize(zcu));
                const slice: InternPool.Key.Slice =
                    .{ .ty = ty.toIntern(), .ptr = ptr.toIntern(), .len = len.toIntern() };
                return .fromInterned(try pt.intern(.{ .slice = slice }));
            }
            if (!bytes.isDefined(offset, size)) return pt.undefValue(ty);
            return pointerValue(context, promoted, ty, try readPointer(context, bytes, offset));
        },
        .optional => {
            const is_null = optionalIsNull(zcu, ty, bytes, offset) orelse return pt.undefValue(ty);
            if (is_null) return pt.nullValue(ty);
            const payload = try read(context, promoted, ty.optionalChild(zcu), bytes, offset);
            const opt: InternPool.Key.Opt = .{ .ty = ty.toIntern(), .val = payload.toIntern() };
            return .fromInterned(try pt.intern(.{ .opt = opt }));
        },
        .error_union => {
            const payload_ty = ty.errorUnionPayload(zcu);
            const error_offset = offset + compiler.codegen.errUnionErrorOffset(payload_ty, zcu);
            const error_int_ty = try pt.errorIntType();
            if (!bytes.isDefined(error_offset, error_int_ty.abiSize(zcu))) return pt.undefValue(ty);
            const error_int = try readScalar(context, error_int_ty, bytes, error_offset);
            const error_value = error_int.toUnsignedInt(zcu);
            if (error_value != 0) {
                const name = errorName(pt, error_value) orelse return error.IllegalBehavior;
                const error_union: InternPool.Key.ErrorUnion =
                    .{ .ty = ty.toIntern(), .val = .{ .err_name = name } };
                return .fromInterned(try pt.intern(.{ .error_union = error_union }));
            }
            const payload_offset = offset + compiler.codegen.errUnionPayloadOffset(payload_ty, zcu);
            const payload = try read(context, promoted, payload_ty, bytes, payload_offset);
            const error_union: InternPool.Key.ErrorUnion =
                .{ .ty = ty.toIntern(), .val = .{ .payload = payload.toIntern() } };
            return .fromInterned(try pt.intern(.{ .error_union = error_union }));
        },
        .@"struct" => if (ty.containerLayout(zcu) != .@"bitpack") {
            const elems = try context.arena.alloc(InternPool.Index, ty.structFieldCount(zcu));
            for (elems, 0..) |*elem, field_index| {
                const field_ty = ty.fieldType(field_index, zcu);
                const field_offset = offset + ty.structFieldOffset(field_index, zcu);
                elem.* = if (ty.structFieldIsComptime(field_index, zcu))
                    (try ty.structFieldValueComptime(pt, field_index)).?.toIntern()
                else if (!field_ty.hasRuntimeBits(zcu))
                    (try field_ty.onePossibleValue(pt)).?.toIntern()
                else
                    (try read(context, promoted, field_ty, bytes, field_offset)).toIntern();
            }
            return pt.aggregateValue(ty, elems);
        },
        .array => {
            const elem_ty = ty.childType(zcu);
            const elem_size = elem_ty.abiSize(zcu);
            const elems = try context.arena.alloc(InternPool.Index, @intCast(ty.arrayLen(zcu)));
            for (elems, 0..) |*elem, index| {
                const elem_offset = offset + index * elem_size;
                elem.* = (try read(context, promoted, elem_ty, bytes, elem_offset)).toIntern();
            }
            return pt.aggregateValue(ty, elems);
        },
        .@"union" => if (ty.containerLayout(zcu) != .@"bitpack") {
            const layout = ty.unionGetLayout(zcu);
            if (layout.tag_size == 0) {
                // * A union without a runtime tag reads back as its backing bytes, as
                // `Sema.reinterpret` reads an extern union.
                const backing_ty = try ty.externUnionBackingType(pt);
                const backing = try read(context, promoted, backing_ty, bytes, offset);
                const un: InternPool.Key.Union =
                    .{ .ty = ty.toIntern(), .tag = .none, .val = backing.toIntern() };
                return .fromInterned(try pt.internUnion(un));
            }
            const tag_ty = ty.unionTagTypeHypothetical(zcu);
            const tag = try readScalar(context, tag_ty, bytes, offset + layout.tagOffset());
            if (tag.isUndef(zcu)) return pt.undefValue(ty);
            const payload_ty = ty.unionFieldType(tag, zcu) orelse return error.IllegalBehavior;
            const payload_offset = offset + ty.structFieldOffset(0, zcu);
            const payload = if (payload_ty.hasRuntimeBits(zcu))
                try read(context, promoted, payload_ty, bytes, payload_offset)
            else
                (try payload_ty.onePossibleValue(pt)).?;
            return pt.unionValue(ty, tag, payload);
        },
        else => {},
    }
    return readScalar(context, ty, bytes, offset);
}

/// Whether the optional of type `ty` at `offset` is null, or null when that is undefined. A
/// pointer-like optional is null when its bytes are zero; any other, when its flag byte after the
/// payload is (see `codegen.generateSymbol`).
pub fn optionalIsNull(zcu: *const compiler.Zcu, ty: Type, bytes: Bytes, offset: u64) ?bool {
    if (ty.optionalReprIsPayload(zcu)) {
        const size = ty.abiSize(zcu);
        if (!bytes.isDefined(offset, size)) return null;
        return std.mem.allEqual(u8, bytes.data[@intCast(offset)..][0..@intCast(size)], 0);
    }
    const flag_offset = offset + ty.optionalChild(zcu).abiSize(zcu);
    if (!bytes.isDefined(flag_offset, 1)) return null;
    return bytes.data[@intCast(flag_offset)] == 0;
}

/// A pointer of type `ptr_ty` read back as a compiler value (see `read`).
fn pointerValue(
    context: Context,
    promoted: *Promoted,
    ptr_ty: Type,
    pointer: Memory.Pointer,
) Error!Value {
    const pt = context.pt;
    const zcu = pt.zcu;
    const memory = context.memory;
    const id = pointer.allocation orelse memory.find(pointer.address) orelse {
        if (arch.current.functionAt) |functionAt| if (functionAt(memory, pointer.address)) |func| {
            const nav = try functionNav(zcu, func);
            const base_addr: InternPool.Key.Ptr.BaseAddr = .{ .nav = nav };
            const ptr: InternPool.Key.Ptr =
                .{ .ty = ptr_ty.toIntern(), .base_addr = base_addr, .byte_offset = 0 };
            return .fromInterned(try pt.intern(.{ .ptr = ptr }));
        };
        return pt.ptrIntValue(ptr_ty, pointer.address);
    };
    const allocation = memory.get(id).*;
    if (!allocation.live or pointer.address < allocation.address) {
        return pt.ptrIntValue(ptr_ty, pointer.address);
    }
    const byte_offset = pointer.address - allocation.address;
    const base_addr: InternPool.Key.Ptr.BaseAddr = switch (allocation.origin) {
        .constant => |base| base,
        .global => |nav| .{ .nav = nav },
        .function => |func| .{ .nav = try functionNav(zcu, func) },
        .local, .mapping, .stack => local: {
            // * A mapping and the stack store untyped bytes, so they read back as an array of
            // them.
            const local_ty: Type = switch (allocation.origin) {
                .local => |ty| ty,
                .mapping, .stack => try pt.arrayType(.{
                    .len = allocation.size,
                    .child = .u8_type,
                }),
                .global, .constant, .function => unreachable,
            };
            const orig_ty = (try localPtrType(pt, local_ty, allocation.alignment)).toIntern();
            const entry = try promoted.getOrPut(context.arena, id);
            if (entry.found_existing) {
                const val = entry.value_ptr.* orelse return error.SelfReferentialLocal;
                break :local .{ .uav = .{ .val = val, .orig_ty = orig_ty } };
            }
            entry.value_ptr.* = null;
            const val = try read(context, promoted, local_ty, allocation.bytes, 0);
            try promoted.put(context.arena, id, val.toIntern());
            break :local .{ .uav = .{ .val = val.toIntern(), .orig_ty = orig_ty } };
        },
    };
    const ptr: InternPool.Key.Ptr =
        .{ .ty = ptr_ty.toIntern(), .base_addr = base_addr, .byte_offset = byte_offset };
    return .fromInterned(try pt.intern(.{ .ptr = ptr }));
}

/// The declaration a function or extern is the value of, which a pointer to it is based on.
fn functionNav(zcu: *compiler.Zcu, func: InternPool.Index) Error!InternPool.Nav.Index {
    return switch (zcu.intern_pool.indexToKey(func)) {
        .func => |info| info.owner_nav,
        .@"extern" => |info| info.owner_nav,
        else => error.MalformedAir,
    };
}

/// The function `nav`'s value is, null when its value isn't a function.
fn navFunction(pt: PerThread, nav: InternPool.Nav.Index) Error!?InternPool.Index {
    const zcu = pt.zcu;
    try pt.ensureNavValUpToDate(nav, null);
    const resolved = zcu.intern_pool.getNav(nav).resolved.?;
    if (Type.fromInterned(resolved.type).zigTypeTag(zcu) != .@"fn") return null;
    return resolved.value;
}

/// The pointer type a local of type `ty` is allocated behind.
fn localPtrType(pt: PerThread, ty: Type, alignment: InternPool.Alignment) Error!Type {
    return pt.ptrType(.{ .child = ty.toIntern(), .flags = .{ .alignment = alignment } });
}

/// The name of the error with integer value `error_value`, read from the global error set as
/// `Sema.zirErrorFromInt` reads it. Value 0 is the non-error status of an error union.
pub fn errorName(pt: PerThread, error_value: u64) ?InternPool.NullTerminatedString {
    if (error_value == 0 or error_value > errorCount(pt)) return null;
    const ip = &pt.zcu.intern_pool;
    const names = ip.global_error_set.shared.names.acquire().view().items(.@"0");
    return names[@intCast(error_value - 1)];
}

/// How many errors the compilation has named, as `Sema.zirErrorFromInt` counts them.
pub fn errorCount(pt: PerThread) u64 {
    const mutate = &pt.zcu.intern_pool.global_error_set.mutate;
    mutate.map.mutex.lockUncancelable(pt.zcu.comp.io);
    defer mutate.map.mutex.unlock(pt.zcu.comp.io);
    return mutate.names.len;
}

/// Reads a scalar, or a vector of scalars, of type `ty` at `offset`: an integer, enum, error,
/// float or bool. A value with an undefined byte is undefined.
pub fn readScalar(context: Context, ty: Type, bytes: Bytes, offset: u64) Error!Value {
    const pt = context.pt;
    const zcu = pt.zcu;
    const size = ty.abiSize(zcu);
    if (ty.zigTypeTag(zcu) == .vector) {
        const elem_ty = ty.childType(zcu);
        if (elem_ty.toIntern() == .bool_type and vectorBoolBitpacked(zcu, ty)) {
            if (!bytes.isDefined(offset, size)) return pt.undefValue(ty);
            const buffer = bytes.data[@intCast(offset)..][0..@intCast(size)];
            return Value.readFromPackedMemory(ty, pt, buffer, 0);
        }
        const elem_size = elem_ty.abiSize(zcu);
        const elems = try context.arena.alloc(InternPool.Index, @intCast(ty.vectorLen(zcu)));
        for (elems, 0..) |*elem, index| {
            const elem_offset = offset + index * elem_size;
            elem.* = (try readScalar(context, elem_ty, bytes, elem_offset)).toIntern();
        }
        return pt.aggregateValue(ty, elems);
    }

    if (!bytes.isDefined(offset, size)) return pt.undefValue(ty);
    const buffer = bytes.data[@intCast(offset)..][0..@intCast(size)];
    switch (ty.zigTypeTag(zcu)) {
        .void => return .void,
        .int => return Value.readIntFromMemory(ty, pt, buffer, context.arena),
        .@"enum" => {
            const backing_ty = ty.backingIntType(zcu);
            const int = try Value.readIntFromMemory(backing_ty, pt, buffer, context.arena);
            return pt.getCoerced(int, ty);
        },
        .error_set => {
            const error_int_ty = try pt.errorIntType();
            const error_int = try Value.readIntFromMemory(error_int_ty, pt, buffer, context.arena);
            const error_value = error_int.toUnsignedInt(zcu);
            const name = errorName(pt, error_value) orelse return error.IllegalBehavior;
            return .fromInterned(try pt.intern(.{ .err = .{ .ty = ty.toIntern(), .name = name } }));
        },
        .bool => return switch (buffer[0]) {
            0 => .false,
            1 => .true,
            else => error.IllegalBehavior,
        },
        .float => {
            const float_size = ty.floatBits(zcu.getTarget()) / 8;
            return Value.readFromPackedMemory(ty, pt, buffer[0..@intCast(float_size)], 0);
        },
        .@"struct", .@"union" => {
            if (ty.containerLayout(zcu) != .@"bitpack") return error.MalformedAir;
            const backing_ty = ty.backingIntType(zcu);
            const backing = try Value.readIntFromMemory(backing_ty, pt, buffer, context.arena);
            return pt.bitpackValue(ty, backing);
        },
        else => return error.MalformedAir,
    }
}
