//! The interpreter's memory: allocations of bytes, laid out as the target lays them out.
//!
//! Every allocation has an address, which never changes and is never given to another
//! allocation, so a pointer to a freed allocation stays recognizably dead. A guard gap follows
//! each allocation, so a pointer one past an allocation's end never addresses the next one.
//!
//! Each byte is defined or not, and each pointer stored in memory carries its provenance: the
//! allocation it points into. A pointer read back from memory keeps its provenance, so it reaches
//! the allocation it was made from, and an access through it is checked against that allocation's
//! bounds and lifetime (see `resolve`). This is the model of Miri, Rust's interpreter (see
//! https://github.com/rust-lang/rust/blob/master/compiler/rustc_middle/src/mir/interpret/allocation.rs).

const std = @import("std");
const compiler = @import("compiler");

const Alignment = compiler.InternPool.Alignment;
const Index = compiler.InternPool.Index;
const Nav = compiler.InternPool.Nav.Index;
const Type = compiler.Type;
const assert = std.debug.assert;

const Memory = @This();

gpa: std.mem.Allocator,
allocations: std.ArrayList(Allocation) = .empty,
/// The address the next allocation is placed at or after.
next_address: u64 = first_address,
/// The allocation of each global and constant, made on its first use (see `Origin`).
named: std.AutoHashMapUnmanaged(Origin.Named, Allocation.Id) = .empty,
/// The contents each global and heap block held before the running line first wrote or unmapped
/// it, so a failed run puts them back (see `endRun`).
journal: std.array_hash_map.Auto(Allocation.Id, Bytes) = .empty,
/// The bytes the live heap blocks hold together (see `map`).
heap_bytes: u64 = 0,
/// The index of the running line's first allocation (see `startRun`).
run_first_allocation: u32 = 0,

/// Where the first allocation is placed, above the page that holds the null address.
pub const first_address: u64 = 0x10000;

/// The unallocated bytes after every allocation.
pub const guard_bytes: u64 = 16;

/// The most bytes the live heap blocks hold together. A map past it fails, as a system's map fails
/// when memory runs out, so a line that allocates without bound stops at `error.OutOfMemory` and
/// the host keeps its own memory.
pub const heap_bytes_max: u64 = 256 * 1024 * 1024;

pub const Error = std.mem.Allocator.Error || error{
    /// An access outside an allocation, through a freed allocation, into a constant, or through a
    /// pointer that addresses no allocation.
    IllegalBehavior,
};

pub const Allocation = struct {
    address: u64,
    size: u64,
    alignment: Alignment,
    origin: Origin,
    live: bool,
    /// Valid while `live`.
    bytes: Bytes,

    pub const Id = enum(u32) { _ };

    fn contains(allocation: Allocation, address: u64) bool {
        return address >= allocation.address and address <= allocation.address + allocation.size;
    }
};

/// What an allocation holds, which decides its lifetime and how a pointer into it reads back as a
/// compiler value.
pub const Origin = union(enum) {
    /// A function's local, of this type, freed when the function returns.
    local: Type,
    /// A container-level `var`, for the session.
    global: Nav,
    /// A read-only constant: the value at this base, for the session.
    constant: compiler.InternPool.Key.Ptr.BaseAddr,
    /// A function's code, which a call through a pointer to it runs.
    function: Index,
    /// A block of untyped bytes the page allocator mapped, until it is unmapped (see `map`).
    heap,

    /// The origins made once per session, keyed so a second use finds the first allocation.
    pub const Named = union(enum) {
        nav: Nav,
        uav: Index,
        comptime_field: Index,
        function: Index,
    };
};

/// A run of bytes as memory holds them: each byte's value, whether it is defined, and the
/// allocation each pointer stored in it points into.
pub const Bytes = struct {
    data: []u8,
    defined: std.bit_set.Dynamic,
    /// The provenance of each pointer stored in `data`, by the pointer's offset.
    provenance: std.array_hash_map.Auto(u64, Allocation.Id),

    /// `len` undefined bytes.
    pub fn init(allocator: std.mem.Allocator, len: u64) Error!Bytes {
        const data = try allocator.alloc(u8, @intCast(len));
        // * Debug fills undefined memory with 0xaa (see `Value.writeToMemory`).
        @memset(data, 0xaa);
        return .{
            .data = data,
            .defined = try .initEmpty(allocator, @intCast(len)),
            .provenance = .empty,
        };
    }

    pub fn deinit(bytes: *Bytes, allocator: std.mem.Allocator) void {
        allocator.free(bytes.data);
        bytes.defined.deinit(allocator);
        bytes.provenance.deinit(allocator);
    }

    /// The `len` bytes at `offset` as a new run.
    pub fn slice(bytes: Bytes, allocator: std.mem.Allocator, offset: u64, len: u64) Error!Bytes {
        var result: Bytes = try .init(allocator, len);
        try result.copy(allocator, 0, bytes, offset, len);
        return result;
    }

    /// Copies `len` bytes of `source` at `source_offset` to `offset`, with their definedness and
    /// the provenance of the pointers stored in them.
    pub fn copy(bytes: *Bytes, allocator: std.mem.Allocator, offset: u64, source: Bytes, source_offset: u64, len: u64) Error!void {
        assert(offset + len <= bytes.data.len);
        assert(source_offset + len <= source.data.len);
        const start: usize = @intCast(offset);
        const source_start: usize = @intCast(source_offset);
        const count: usize = @intCast(len);
        @memmove(bytes.data[start..][0..count], source.data[source_start..][0..count]);
        for (0..count) |index| bytes.defined.setValue(start + index, source.defined.isSet(source_start + index));

        bytes.clearProvenance(offset, len);
        var entries = source.provenance.iterator();
        while (entries.next()) |entry| {
            const pointer_offset = entry.key_ptr.*;
            if (pointer_offset < source_offset or pointer_offset >= source_offset + len) continue;
            try bytes.provenance.put(allocator, offset + (pointer_offset - source_offset), entry.value_ptr.*);
        }
    }

    /// Whether every one of the `len` bytes at `offset` is defined.
    pub fn isDefined(bytes: Bytes, offset: u64, len: u64) bool {
        for (0..@intCast(len)) |index| {
            if (!bytes.defined.isSet(@intCast(offset + index))) return false;
        }
        return true;
    }

    /// Marks the `len` bytes at `offset` defined or undefined. Undefined bytes read 0xaa, as Debug
    /// fills them.
    pub fn setDefined(bytes: *Bytes, offset: u64, len: u64, defined: bool) void {
        if (len == 0) return;
        bytes.defined.setRangeValue(.{ .start = @intCast(offset), .end = @intCast(offset + len) }, defined);
        if (!defined) @memset(bytes.data[@intCast(offset)..][0..@intCast(len)], 0xaa);
    }

    /// Forgets the provenance of every pointer stored in the `len` bytes at `offset`.
    pub fn clearProvenance(bytes: *Bytes, offset: u64, len: u64) void {
        var index: usize = 0;
        while (index < bytes.provenance.count()) {
            const pointer_offset = bytes.provenance.keys()[index];
            if (pointer_offset >= offset and pointer_offset < offset + len) {
                bytes.provenance.swapRemoveAt(index);
            } else index += 1;
        }
    }
};

/// A pointer as the interpreter holds it: the address and the allocation it was made from.
pub const Pointer = struct {
    /// Null for an address made from an integer (`@ptrFromInt`), which resolves by address.
    allocation: ?Allocation.Id,
    address: u64,
};

pub fn init(gpa: std.mem.Allocator) Memory {
    return .{ .gpa = gpa };
}

pub fn deinit(memory: *Memory) void {
    for (memory.allocations.items) |*allocation| {
        if (allocation.live) allocation.bytes.deinit(memory.gpa);
    }
    memory.allocations.deinit(memory.gpa);
    memory.named.deinit(memory.gpa);
    for (memory.journal.values()) |*bytes| bytes.deinit(memory.gpa);
    memory.journal.deinit(memory.gpa);
}

/// Frees every allocation and starts addresses over, as a session does when its lines are removed.
pub fn reset(memory: *Memory) void {
    memory.deinit();
    memory.* = .init(memory.gpa);
}

/// A new allocation of `size` undefined bytes, at the next address `alignment` allows.
pub fn allocate(memory: *Memory, origin: Origin, size: u64, alignment: Alignment) Error!Allocation.Id {
    const address = alignment.forward(memory.next_address);
    memory.next_address = address + @max(size, 1) + guard_bytes;
    const id: Allocation.Id = @fromBackingInt(@intCast(memory.allocations.items.len));
    var bytes: Bytes = try .init(memory.gpa, size);
    errdefer bytes.deinit(memory.gpa);
    try memory.allocations.append(memory.gpa, .{
        .address = address,
        .size = size,
        .alignment = alignment,
        .origin = origin,
        .live = true,
        .bytes = bytes,
    });
    return id;
}

/// Frees a local allocation. Its address stays reserved, so a pointer to it reads as dangling.
pub fn free(memory: *Memory, id: Allocation.Id) void {
    const allocation = memory.get(id);
    assert(allocation.live);
    assert(allocation.origin == .local);
    allocation.bytes.deinit(memory.gpa);
    allocation.live = false;
}

/// A new heap block of `size` undefined bytes, at the next address `alignment` allows. Returns null
/// when the block would take the heap past `heap_bytes_max` or the host is out of memory, as a
/// system's map fails.
pub fn map(memory: *Memory, size: u64, alignment: Alignment) ?Allocation.Id {
    assert(size > 0);
    assert(memory.heap_bytes <= heap_bytes_max);
    if (size > heap_bytes_max - memory.heap_bytes) return null;
    const id = memory.allocate(.heap, size, alignment) catch |err| switch (err) {
        error.OutOfMemory => return null,
        error.IllegalBehavior => unreachable,
    };
    memory.heap_bytes += size;
    return id;
}

/// Unmaps the heap block `pointer` starts, which holds `size` bytes. Any other pointer or size is
/// illegal behavior, as is unmapping a block twice. Its address stays reserved, so a pointer to it
/// reads as dangling.
pub fn unmap(memory: *Memory, pointer: Pointer, size: u64) Error!void {
    const id = pointer.allocation orelse memory.find(pointer.address) orelse return error.IllegalBehavior;
    const allocation = memory.get(id);
    if (allocation.origin != .heap or !allocation.live) return error.IllegalBehavior;
    if (pointer.address != allocation.address or size != allocation.size) return error.IllegalBehavior;

    try memory.journalWrite(id);
    allocation.bytes.deinit(memory.gpa);
    allocation.live = false;
    memory.heap_bytes -= allocation.size;
}

pub fn get(memory: *Memory, id: Allocation.Id) *Allocation {
    return &memory.allocations.items[@backingInt(id)];
}

/// The allocation whose bytes, or the position one past them, hold `address`. Allocations are
/// placed at growing addresses, so the table is sorted.
pub fn find(memory: *Memory, address: u64) ?Allocation.Id {
    const items = memory.allocations.items;
    var low: usize = 0;
    var high: usize = items.len;
    while (low < high) {
        const middle = low + (high - low) / 2;
        if (items[middle].address <= address) low = middle + 1 else high = middle;
    }
    if (low == 0) return null;
    const candidate = low - 1;
    if (!items[candidate].contains(address)) return null;
    return @fromBackingInt(@intCast(candidate));
}

/// The allocation `pointer` reaches and the offset of its address there, after checking that the
/// allocation is live and holds `len` bytes from that offset. A pointer without provenance
/// resolves by address. A write is also checked against the constants' read-only bytes.
pub fn resolve(memory: *Memory, pointer: Pointer, len: u64, access: enum { read, write }) Error!struct { id: Allocation.Id, offset: u64 } {
    const id = pointer.allocation orelse memory.find(pointer.address) orelse return error.IllegalBehavior;
    const allocation = memory.get(id);
    if (!allocation.live) return error.IllegalBehavior;
    if (pointer.address < allocation.address) return error.IllegalBehavior;
    const offset = pointer.address - allocation.address;
    if (offset + len > allocation.size) return error.IllegalBehavior;
    if (access == .write) switch (allocation.origin) {
        .local => {},
        .global, .heap => try memory.journalWrite(id),
        .constant, .function => return error.IllegalBehavior,
    };
    return .{ .id = id, .offset = offset };
}

/// Records a global's or heap block's contents before the running line first writes or unmaps it.
/// A heap block the line mapped itself goes when the line fails, so it has nothing to record.
fn journalWrite(memory: *Memory, id: Allocation.Id) Error!void {
    const allocation = memory.get(id);
    if (allocation.origin == .heap and @backingInt(id) >= memory.run_first_allocation) return;
    const entry = try memory.journal.getOrPut(memory.gpa, id);
    if (entry.found_existing) return;
    entry.value_ptr.* = allocation.bytes.slice(memory.gpa, 0, allocation.size) catch |err| {
        memory.journal.swapRemoveAt(entry.index);
        return err;
    };
}

/// Starts a line's run, which the allocations made from here on belong to.
pub fn startRun(memory: *Memory) void {
    assert(memory.journal.count() == 0);
    memory.run_first_allocation = @intCast(memory.allocations.items.len);
}

/// Ends a line's run. A run that failed puts back every global and heap block it wrote, maps again
/// every heap block it unmapped, and unmaps every heap block it mapped.
pub fn endRun(memory: *Memory, succeeded: bool) void {
    for (memory.journal.keys(), memory.journal.values()) |id, *saved| {
        if (!succeeded) {
            const allocation = memory.get(id);
            if (allocation.live) {
                allocation.bytes.deinit(memory.gpa);
            } else {
                assert(allocation.origin == .heap);
                allocation.live = true;
                memory.heap_bytes += allocation.size;
            }
            allocation.bytes = saved.*;
        } else saved.deinit(memory.gpa);
    }
    memory.journal.clearRetainingCapacity();

    if (succeeded) return;
    for (memory.allocations.items[memory.run_first_allocation..]) |*allocation| {
        if (allocation.origin != .heap or !allocation.live) continue;
        allocation.bytes.deinit(memory.gpa);
        allocation.live = false;
        memory.heap_bytes -= allocation.size;
    }
}
