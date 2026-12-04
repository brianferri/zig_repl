//! The wasm linear memory instructions, `@wasmMemorySize` and `@wasmMemoryGrow`, over the
//! interpreter's memory. Linear memory 0 is the interpreter's whole address space: its size counts
//! the pages up to the next free address, and growing it maps new pages at that address, so the
//! pages a program grows begin where `@wasmMemoryGrow` says they do.

const std = @import("std");
const os = @import("../os.zig");
const Memory = @import("../Memory.zig");

const assert = std.debug.assert;

const page_size: u64 = std.wasm.page_size;

/// The wasm architecture's linear memory instructions.
pub const architecture: os.Architecture = .{
    .memorySize = memorySize,
    .memoryGrow = memoryGrow,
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
