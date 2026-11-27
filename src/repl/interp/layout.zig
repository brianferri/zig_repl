//! Compiler values and the bytes memory holds them as, in the layout the backend gives them (see
//! `codegen.generateSymbol`), so interpreted code reads and writes memory as compiled code does.
//!
//! The compiler writes and reads each scalar and each type of well-defined layout
//! (`Value.writeToMemory`, `Value.readIntFromMemory`, `Value.readFromPackedMemory`). This file
//! adds what those leave out: the walk over the other composite types, placing each part where
//! the compiler's layout queries put it, and pointers, which memory stores as an address together
//! with the allocation it points into (see `Memory`).

const std = @import("std");
const compiler = @import("compiler");
const Memory = @import("Memory.zig");

const InternPool = compiler.InternPool;
const PerThread = compiler.Zcu.PerThread;
const Type = compiler.Type;
const Value = compiler.Value;
const Bytes = Memory.Bytes;
const assert = std.debug.assert;

pub const Error = compiler.Zcu.CompileError || error{
    /// A global's or constant's declaration failed analysis on its first use.
    AnalysisFail,
    /// An access outside an allocation or through a freed one, or a value bytes can't hold.
    IllegalBehavior,
    /// A value of a kind runtime code never holds, such as a type.
    MalformedAir,
    /// A result reaches a local whose final value points back into itself, which an anon decl
    /// cannot hold (see `Sema.zirMakePtrConst`).
    SelfReferentialLocal,
};

pub const Context = struct {
    pt: PerThread,
    memory: *Memory,
    /// Holds the bytes a run computes, which end with the run.
    arena: std.mem.Allocator,
};

/// The width of an address on the target, in bytes.
pub fn pointerSize(zcu: *const compiler.Zcu) u64 {
    return @divExact(zcu.getTarget().ptrBitWidth(), 8);
}

/// `value` as a new run of bytes of its type's size.
pub fn encode(context: Context, value: Value) Error!Bytes {
    var bytes: Bytes = try .init(context.arena, value.typeOf(context.pt.zcu).abiSize(context.pt.zcu));
    try write(context, context.arena, &bytes, 0, value);
    return bytes;
}

/// Writes `value` at `offset` of `bytes`, which `allocator` owns. Padding stays undefined.
pub fn write(context: Context, allocator: std.mem.Allocator, bytes: *Bytes, offset: u64, value: Value) Error!void {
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
            try write(context, allocator, bytes, offset + pointerSize(zcu), .fromInterned(slice.len));
            return;
        },
        .opt => |opt| {
            if (ty.optionalReprIsPayload(zcu)) {
                if (opt.val != .none) return write(context, allocator, bytes, offset, .fromInterned(opt.val));
                // * A null pointer-like optional is all zero bytes (see `codegen.generateSymbol`).
                @memset(bytes.data[@intCast(offset)..][0..@intCast(size)], 0);
                return bytes.setDefined(offset, size, true);
            }
            const payload_ty = ty.optionalChild(zcu);
            const payload_size = payload_ty.abiSize(zcu);
            bytes.setDefined(offset, size, false);
            if (opt.val != .none) try write(context, allocator, bytes, offset, .fromInterned(opt.val));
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
            try write(context, allocator, bytes, offset + error_offset, try pt.intValue(try pt.errorIntType(), error_value));
            switch (error_union.val) {
                .payload => |payload| {
                    const payload_offset = compiler.codegen.errUnionPayloadOffset(payload_ty, zcu);
                    try write(context, allocator, bytes, offset + payload_offset, .fromInterned(payload));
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
                    if (ty.structFieldIsComptime(field_index, zcu) or !field_ty.hasRuntimeBits(zcu)) continue;
                    const field_value = try aggregateElem(pt, aggregate, field_ty, field_index);
                    try write(context, allocator, bytes, offset + ty.structFieldOffset(field_index, zcu), field_value);
                }
                return;
            },
            .array, .vector => {
                const elem_ty = ty.childType(zcu);
                // * The backend bit-packs a `bool` vector (see `codegen.generateSymbol`).
                if (ty.zigTypeTag(zcu) == .vector and elem_ty.toIntern() == .bool_type and zcu.comp.getZigBackend() != .stage2_wasm) {
                    const buffer = bytes.data[@intCast(offset)..][0..@intCast(size)];
                    @memset(buffer, 0);
                    value.writeToPackedMemory(zcu, buffer, 0);
                    return bytes.setDefined(offset, size, true);
                }
                bytes.setDefined(offset, size, false);
                const elem_size = elem_ty.abiSize(zcu);
                const len = ty.arrayLenIncludingSentinel(zcu);
                for (0..@intCast(len)) |index| {
                    const elem_value = if (index == ty.arrayLen(zcu)) ty.sentinel(zcu).? else try aggregateElem(pt, aggregate, elem_ty, index);
                    try write(context, allocator, bytes, offset + index * elem_size, elem_value);
                }
                return;
            },
            else => {},
        },
        .un => |un| if (ty.containerLayout(zcu) != .@"bitpack") {
            const layout = ty.unionGetLayout(zcu);
            bytes.setDefined(offset, size, false);
            if (layout.tag_size > 0) try write(context, allocator, bytes, offset + layout.tagOffset(), .fromInterned(un.tag));
            if (layout.payload_size > 0 and Value.fromInterned(un.val).typeOf(zcu).hasRuntimeBits(zcu)) {
                try write(context, allocator, bytes, offset + ty.structFieldOffset(0, zcu), .fromInterned(un.val));
            }
            return;
        },
        .func, .@"extern", .enum_literal => return error.MalformedAir,
        else => {},
    }

    // * Every remaining value has a well-defined layout, which the compiler writes itself.
    value.writeToMemory(zcu, bytes.data[@intCast(offset)..][0..@intCast(size)]) catch |err| switch (err) {
        error.OutOfMemory => return error.OutOfMemory,
        error.ReinterpretDeclRef, error.IllDefinedMemoryLayout => return error.MalformedAir,
    };
    bytes.setDefined(offset, size, true);
}

/// Element `index` of an aggregate's storage, as a value of `elem_ty`.
fn aggregateElem(pt: PerThread, aggregate: InternPool.Key.Aggregate, elem_ty: Type, index: usize) Error!Value {
    return switch (aggregate.storage) {
        .bytes => |bytes| pt.intValue(elem_ty, bytes.at(index, &pt.zcu.intern_pool)),
        .elems => |elems| .fromInterned(elems[index]),
        .repeated_elem => |elem| .fromInterned(elem),
    };
}

/// Stores `pointer`: its address, as an integer of the target's address width, and its provenance.
pub fn writePointer(context: Context, allocator: std.mem.Allocator, bytes: *Bytes, offset: u64, pointer: Memory.Pointer) Error!void {
    const pt = context.pt;
    const size = pointerSize(pt.zcu);
    const address = try pt.intValue(.fromInterned(.usize_type), pointer.address);
    address.writeToMemory(pt.zcu, bytes.data[@intCast(offset)..][0..@intCast(size)]) catch |err| switch (err) {
        error.OutOfMemory => return error.OutOfMemory,
        error.ReinterpretDeclRef, error.IllDefinedMemoryLayout => unreachable,
    };
    bytes.setDefined(offset, size, true);
    bytes.clearProvenance(offset, size);
    if (pointer.allocation) |id| try bytes.provenance.put(allocator, offset, id);
}

/// The pointer stored at `offset`. Reading a pointer from undefined bytes is illegal behavior;
/// bytes that hold an address without provenance read as a pointer resolved by address.
pub fn readPointer(context: Context, bytes: Bytes, offset: u64) Error!Memory.Pointer {
    const pt = context.pt;
    const size = pointerSize(pt.zcu);
    if (!bytes.isDefined(offset, size)) return error.IllegalBehavior;
    const address = try Value.readIntFromMemory(.fromInterned(.usize_type), pt, bytes.data[@intCast(offset)..][0..@intCast(size)], context.arena);
    return .{ .allocation = bytes.provenance.get(offset), .address = address.toUnsignedInt(pt.zcu) };
}

/// The pointer a compiler pointer constant holds: its base's allocation (see `namedAllocation`)
/// and the address its derivation reaches, as the backend lowers a pointer constant (see
/// `codegen.lowerPtr`).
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
                const payload_ty = Value.fromInterned(eu_ptr).typeOf(zcu).childType(zcu).errorUnionPayload(zcu);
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
                offset += switch (base_ptr_ty.childType(zcu).zigTypeTag(zcu)) {
                    .pointer => switch (field.index) {
                        Value.slice_ptr_index => 0,
                        Value.slice_len_index => pointerSize(zcu),
                        else => return error.MalformedAir,
                    },
                    else => compiler.codegen.fieldOffset(base_ptr_ty, .fromInterned(ptr.ty), @intCast(field.index), zcu),
                };
                current = field.base;
                continue;
            },
            .arr_elem => |arr_elem| {
                offset += Value.fromInterned(arr_elem.base).typeOf(zcu).childType(zcu).abiSize(zcu) * arr_elem.index;
                current = arr_elem.base;
                continue;
            },
            // ! The interpreter keeps its locals in its own memory, so no constant points into a
            // comptime allocation.
            .comptime_alloc => return error.MalformedAir,
        };
        const id = try namedAllocation(context, named);
        return .{ .allocation = id, .address = context.memory.get(id).address + offset };
    }
}

/// The allocation that holds a global, a constant, or a function's code, made and filled on its
/// first use. A container-level `var` is a global; a `const`, an anon decl or a comptime field is
/// a read-only constant.
pub fn namedAllocation(context: Context, named: Memory.Origin.Named) Error!Memory.Allocation.Id {
    const pt = context.pt;
    const zcu = pt.zcu;
    const ip = &zcu.intern_pool;
    const memory = context.memory;
    if (memory.named.get(named)) |id| return id;

    const value: Value, const origin: Memory.Origin, const alignment: InternPool.Alignment = switch (named) {
        .nav => |nav| nav: {
            try pt.ensureNavValUpToDate(nav, null);
            const resolved = ip.getNav(nav).resolved.?;
            const resolved_value: Value = .fromInterned(resolved.value);
            if (Type.fromInterned(resolved.type).zigTypeTag(zcu) == .@"fn") {
                return namedAllocation(context, .{ .function = resolved.value });
            }
            const nav_origin: Memory.Origin = if (resolved.@"const") .{ .constant = .{ .nav = nav } } else .{ .global = nav };
            break :nav .{ resolved_value, nav_origin, resolved.@"align" };
        },
        .uav => |uav| .{ .fromInterned(uav), .{ .constant = .{ .uav = .{ .val = uav, .orig_ty = (try pt.singleConstPtrType(Value.fromInterned(uav).typeOf(zcu))).toIntern() } } }, .none },
        .comptime_field => |field_value| .{ .fromInterned(field_value), .{ .constant = .{ .comptime_field = field_value } }, .none },
        .function => |func| {
            const id = try memory.allocate(.{ .function = func }, 0, .@"1");
            try memory.named.put(memory.gpa, named, id);
            return id;
        },
    };
    const ty = value.typeOf(zcu);
    const size = ty.abiSize(zcu);
    const id = try memory.allocate(origin, size, if (alignment == .none) ty.abiAlignment(zcu) else alignment);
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

/// The locals a result read back points into, each with the anon decl that holds its final
/// value, or null while that local is being read (see `read`).
pub const Promoted = std.AutoHashMapUnmanaged(Memory.Allocation.Id, ?InternPool.Index);

/// Reads the value of type `ty` at `offset` back as a compiler value, for a result that outlives
/// the run. A pointer reads back by what its allocation holds: a constant at its base, a global as
/// its declaration, a function as its owner declaration, and a live local as an anon decl holding
/// the local's final value, as `Sema.zirMakePtrConst` promotes a finished local. A pointer
/// without a live allocation reads back as its address.
pub fn read(context: Context, promoted: *Promoted, ty: Type, bytes: Bytes, offset: u64) Error!Value {
    const pt = context.pt;
    const zcu = pt.zcu;
    const size = ty.abiSize(zcu);
    switch (ty.zigTypeTag(zcu)) {
        .pointer => {
            if (ty.isSlice(zcu)) {
                if (!bytes.isDefined(offset, size)) return pt.undefValue(ty);
                const ptr = try read(context, promoted, ty.slicePtrFieldType(zcu), bytes, offset);
                const len = try readScalar(context, .fromInterned(.usize_type), bytes, offset + pointerSize(zcu));
                return .fromInterned(try pt.intern(.{ .slice = .{ .ty = ty.toIntern(), .ptr = ptr.toIntern(), .len = len.toIntern() } }));
            }
            if (!bytes.isDefined(offset, size)) return pt.undefValue(ty);
            return pointerValue(context, promoted, ty, try readPointer(context, bytes, offset));
        },
        .optional => {
            const payload_ty = ty.optionalChild(zcu);
            const is_null = if (ty.optionalReprIsPayload(zcu)) is_null: {
                if (!bytes.isDefined(offset, size)) return pt.undefValue(ty);
                break :is_null std.mem.allEqual(u8, bytes.data[@intCast(offset)..][0..@intCast(size)], 0);
            } else is_null: {
                const flag_offset = offset + payload_ty.abiSize(zcu);
                if (!bytes.isDefined(flag_offset, 1)) return pt.undefValue(ty);
                break :is_null bytes.data[@intCast(flag_offset)] == 0;
            };
            if (is_null) return pt.nullValue(ty);
            const payload = try read(context, promoted, payload_ty, bytes, offset);
            return .fromInterned(try pt.intern(.{ .opt = .{ .ty = ty.toIntern(), .val = payload.toIntern() } }));
        },
        .error_union => {
            const payload_ty = ty.errorUnionPayload(zcu);
            const error_offset = offset + compiler.codegen.errUnionErrorOffset(payload_ty, zcu);
            const error_int_ty = try pt.errorIntType();
            if (!bytes.isDefined(error_offset, error_int_ty.abiSize(zcu))) return pt.undefValue(ty);
            const error_value = (try readScalar(context, error_int_ty, bytes, error_offset)).toUnsignedInt(zcu);
            if (error_value != 0) {
                const name = errorName(pt, error_value) orelse return error.IllegalBehavior;
                return .fromInterned(try pt.intern(.{ .error_union = .{ .ty = ty.toIntern(), .val = .{ .err_name = name } } }));
            }
            const payload_offset = offset + compiler.codegen.errUnionPayloadOffset(payload_ty, zcu);
            const payload = try read(context, promoted, payload_ty, bytes, payload_offset);
            return .fromInterned(try pt.intern(.{ .error_union = .{ .ty = ty.toIntern(), .val = .{ .payload = payload.toIntern() } } }));
        },
        .@"struct" => if (ty.containerLayout(zcu) != .@"bitpack") {
            const elems = try context.arena.alloc(InternPool.Index, ty.structFieldCount(zcu));
            for (elems, 0..) |*elem, field_index| {
                const field_ty = ty.fieldType(field_index, zcu);
                elem.* = if (ty.structFieldIsComptime(field_index, zcu))
                    (try ty.structFieldValueComptime(pt, field_index)).?.toIntern()
                else if (!field_ty.hasRuntimeBits(zcu))
                    (try field_ty.onePossibleValue(pt)).?.toIntern()
                else
                    (try read(context, promoted, field_ty, bytes, offset + ty.structFieldOffset(field_index, zcu))).toIntern();
            }
            return pt.aggregateValue(ty, elems);
        },
        .array => {
            const elem_ty = ty.childType(zcu);
            const elems = try context.arena.alloc(InternPool.Index, @intCast(ty.arrayLen(zcu)));
            for (elems, 0..) |*elem, index| {
                elem.* = (try read(context, promoted, elem_ty, bytes, offset + index * elem_ty.abiSize(zcu))).toIntern();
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
                return .fromInterned(try pt.internUnion(.{ .ty = ty.toIntern(), .tag = .none, .val = backing.toIntern() }));
            }
            const tag_ty = ty.unionTagTypeHypothetical(zcu);
            const tag = try readScalar(context, tag_ty, bytes, offset + layout.tagOffset());
            if (tag.isUndef(zcu)) return pt.undefValue(ty);
            const payload_ty = ty.unionFieldType(tag, zcu) orelse return error.IllegalBehavior;
            const payload = if (payload_ty.hasRuntimeBits(zcu))
                try read(context, promoted, payload_ty, bytes, offset + ty.structFieldOffset(0, zcu))
            else
                (try payload_ty.onePossibleValue(pt)).?;
            return pt.unionValue(ty, tag, payload);
        },
        else => {},
    }
    return readScalar(context, ty, bytes, offset);
}

/// A pointer of type `ptr_ty` read back as a compiler value (see `read`).
fn pointerValue(context: Context, promoted: *Promoted, ptr_ty: Type, pointer: Memory.Pointer) Error!Value {
    const pt = context.pt;
    const zcu = pt.zcu;
    const memory = context.memory;
    const id = pointer.allocation orelse memory.find(pointer.address) orelse return pt.ptrIntValue(ptr_ty, pointer.address);
    const allocation = memory.get(id).*;
    if (!allocation.live or pointer.address < allocation.address) return pt.ptrIntValue(ptr_ty, pointer.address);
    const byte_offset = pointer.address - allocation.address;
    const base_addr: InternPool.Key.Ptr.BaseAddr = switch (allocation.origin) {
        .constant => |base| base,
        .global => |nav| .{ .nav = nav },
        .function => |func| .{ .nav = switch (zcu.intern_pool.indexToKey(func)) {
            .func => |info| info.owner_nav,
            .@"extern" => |info| info.owner_nav,
            else => return error.MalformedAir,
        } },
        .local, .heap => local: {
            // * A heap block holds the untyped bytes an allocator hands out, so it reads back as an
            // array of them.
            const local_ty: Type = switch (allocation.origin) {
                .local => |ty| ty,
                .heap => try pt.arrayType(.{ .len = allocation.size, .child = .u8_type }),
                .global, .constant, .function => unreachable,
            };
            const entry = try promoted.getOrPut(context.arena, id);
            if (entry.found_existing) {
                const val = entry.value_ptr.* orelse return error.SelfReferentialLocal;
                break :local .{ .uav = .{ .val = val, .orig_ty = (try localPtrType(pt, local_ty, allocation.alignment)).toIntern() } };
            }
            entry.value_ptr.* = null;
            const val = try read(context, promoted, local_ty, allocation.bytes, 0);
            try promoted.put(context.arena, id, val.toIntern());
            break :local .{ .uav = .{ .val = val.toIntern(), .orig_ty = (try localPtrType(pt, local_ty, allocation.alignment)).toIntern() } };
        },
    };
    return .fromInterned(try pt.intern(.{ .ptr = .{ .ty = ptr_ty.toIntern(), .base_addr = base_addr, .byte_offset = byte_offset } }));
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
    return ip.global_error_set.shared.names.acquire().view().items(.@"0")[@intCast(error_value - 1)];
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
        if (elem_ty.toIntern() == .bool_type and zcu.comp.getZigBackend() != .stage2_wasm) {
            if (!bytes.isDefined(offset, size)) return pt.undefValue(ty);
            return Value.readFromPackedMemory(ty, pt, bytes.data[@intCast(offset)..][0..@intCast(size)], 0);
        }
        const elems = try context.arena.alloc(InternPool.Index, @intCast(ty.vectorLen(zcu)));
        for (elems, 0..) |*elem, index| {
            elem.* = (try readScalar(context, elem_ty, bytes, offset + index * elem_ty.abiSize(zcu))).toIntern();
        }
        return pt.aggregateValue(ty, elems);
    }

    if (!bytes.isDefined(offset, size)) return pt.undefValue(ty);
    const buffer = bytes.data[@intCast(offset)..][0..@intCast(size)];
    switch (ty.zigTypeTag(zcu)) {
        .void => return .void,
        .int => return Value.readIntFromMemory(ty, pt, buffer, context.arena),
        .@"enum" => return pt.getCoerced(try Value.readIntFromMemory(ty.backingIntType(zcu), pt, buffer, context.arena), ty),
        .error_set => {
            const error_value = (try Value.readIntFromMemory(try pt.errorIntType(), pt, buffer, context.arena)).toUnsignedInt(zcu);
            const name = errorName(pt, error_value) orelse return error.IllegalBehavior;
            return .fromInterned(try pt.intern(.{ .err = .{ .ty = ty.toIntern(), .name = name } }));
        },
        .bool => return switch (buffer[0]) {
            0 => .false,
            1 => .true,
            else => error.IllegalBehavior,
        },
        .float => return Value.readFromPackedMemory(ty, pt, buffer[0..@intCast(ty.floatBits(zcu.getTarget()) / 8)], 0),
        .@"struct", .@"union" => {
            if (ty.containerLayout(zcu) != .@"bitpack") return error.MalformedAir;
            return pt.bitpackValue(ty, try Value.readIntFromMemory(ty.backingIntType(zcu), pt, buffer, context.arena));
        },
        else => return error.MalformedAir,
    }
}
