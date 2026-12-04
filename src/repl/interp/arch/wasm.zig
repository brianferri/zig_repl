//! The wasm architecture as the interpreter presents it: its linear memory instructions, and its
//! function table, which compiled wasm code addresses functions through.
//!
//! Linear memory 0 is the interpreter's whole address space: its size counts the pages up to the
//! next free address, and growing it maps new pages at that address, so the pages a program grows
//! begin where `@wasmMemoryGrow` says they do.
//!
//! Wasm code doesn't have a return address to read, so its backend lowers `@returnAddress` to 0
//! (see `codegen.wasm.CodeGen.airRetAddr`), and its calls don't push a frame record: a frame is the
//! stretch of the shadow stack the function reserves, and `@frameAddress` is its stack pointer (see
//! `codegen.wasm.CodeGen.airFrameAddress`).

const std = @import("std");
const compiler = @import("compiler");
const arch = @import("../arch.zig");
const Memory = @import("../Memory.zig");

const Index = compiler.InternPool.Index;
const assert = std.debug.assert;

const page_size: u64 = std.wasm.page_size;

pub const architecture: arch.Architecture = .{
    .memorySize = memorySize,
    .memoryGrow = memoryGrow,
    .functionAddress = functionAddress,
    .functionAt = functionAt,
    .has_return_address = false,
    .has_frame_record = false,
};

/// The pages linear memory spans: every page up to the next free address.
fn memorySize(memory: *const Memory) u64 {
    return std.math.divCeil(u64, memory.next_address, page_size) catch unreachable;
}

/// Grows linear memory by `delta` pages of zero bytes, as wasm grows memory, and returns its size
/// before. Returns -1, growing nothing, when the pages would pass `Memory.mapped_bytes_max`.
fn memoryGrow(memory: *Memory, delta: u64) i64 {
    const size = memorySize(memory);
    if (delta == 0) return @intCast(size);

    const bytes = std.math.mul(u64, delta, page_size) catch return -1;
    const id = memory.map(bytes, .fromByteUnits(page_size)) orelse return -1;
    // ? The next free address lies within the last page of linear memory, so the first page
    // boundary at or after it is where linear memory ends, and where the grown pages start.
    assert(memory.get(id).address == size * page_size);
    return @intCast(size);
}

/// `func`'s index in the function table (see `Memory.function_table`). Entries are numbered from 1,
/// in the order the program first takes each function's address, so 0 stays the null pointer, as
/// the linker numbers `__indirect_function_table` (see `link.Wasm.Flush`). The entries are all
/// below `Memory.first_address`, where nothing else is placed.
fn functionAddress(memory: *Memory, func: Index) Memory.Error!u64 {
    const table = &memory.function_table;
    const position = std.mem.findScalar(Index, table.items, func) orelse position: {
        try table.append(memory.gpa, func);
        break :position table.items.len - 1;
    };
    const index = position + 1;
    // ! A table past the addresses below the first allocation would collide with them.
    if (index >= Memory.first_address) return error.OutOfMemory;
    return index;
}

/// The function at `address` in the function table, if there is an entry there.
fn functionAt(memory: *const Memory, address: u64) ?Index {
    const table = memory.function_table.items;
    if (address == 0 or address > table.len) return null;
    return table[@intCast(address - 1)];
}
