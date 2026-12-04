//! The interpreter's memory: allocations of bytes, laid out as the target lays them out.
//!
//! Every allocation has an address, which never changes and is never given to another
//! allocation, so a pointer to a freed allocation stays recognizably dead. Allocations are placed
//! at growing addresses, and a guard gap follows each but a mapping (see `guardAfter`).
//!
//! Each byte is defined or not, and each pointer stored in memory carries its provenance: the
//! allocation it points into. A pointer read back from memory carries its provenance, so it reaches
//! the allocation it was made from, and an access through it is checked against that allocation's
//! bounds and lifetime (see `resolve`).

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
/// What each global and mapping stored before the running line first changed it, so a failed run
/// puts it back (see `endRun`).
journal: std.array_hash_map.Auto(Allocation.Id, Saved) = .empty,
/// How many bytes the mappings have mapped, together (see `map`).
mapped_bytes: u64 = 0,
/// The index of the running line's first allocation (see `startRun`).
run_first_allocation: u32 = 0,
/// The functions whose address the program took on a wasm target, where a function's address is
/// its index in the function table (see `tableIndex`).
function_table: std.ArrayList(Index) = .empty,

/// Where the first allocation is placed, above the page that contains the null address.
pub const first_address: u64 = 0x10000;

/// The unallocated bytes after every allocation but a mapping (see `guardAfter`).
pub const guard_bytes: u64 = 16;

/// The unallocated bytes after an allocation of `origin`. A guard separates two allocations, so a
/// pointer one past an allocation doesn't address the next one. A mapping gets zero: the operating
/// system places mappings next to each other, and wasm's linear memory grows as one run of pages.
fn guardAfter(origin: Origin) u64 {
    return switch (origin) {
        .mapping => 0,
        .local, .global, .constant, .function, .stack => guard_bytes,
    };
}

/// The most bytes the mappings may have mapped together. A map past it fails, as the operating
/// system's fails when the process runs out of memory, so a line that allocates without bound
/// stops at `error.OutOfMemory` and the host's own memory stays available.
pub const mapped_bytes_max: u64 = 256 * 1024 * 1024;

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
    /// Which of a mapping's bytes are mapped (see `unmap`); empty for every other origin. Valid
    /// while `live`.
    mapped: std.bit_set.Dynamic = .{},

    pub const Id = enum(u32) { _ };

    fn contains(allocation: Allocation, address: u64) bool {
        return address >= allocation.address and address <= allocation.address + allocation.size;
    }

    /// Whether every one of the `len` bytes at `offset` is mapped. Every byte of an allocation
    /// other than a mapping is.
    fn isMapped(allocation: Allocation, offset: u64, len: u64) bool {
        if (allocation.origin != .mapping) return true;
        for (0..@intCast(len)) |index| {
            if (!allocation.mapped.isSet(@intCast(offset + index))) return false;
        }
        return true;
    }
};

/// A live allocation's state before the running line changed it (see `journal`).
const Saved = struct {
    bytes: Bytes,
    mapped: std.bit_set.Dynamic,

    fn deinit(saved: *Saved, allocator: std.mem.Allocator) void {
        saved.bytes.deinit(allocator);
        saved.mapped.deinit(allocator);
    }
};

/// What an allocation stores, which decides its lifetime and how a pointer into it reads back as a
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
    /// Untyped bytes the program mapped from the operating system, each mapped until the program
    /// unmaps it (see `map` and `unmap`).
    mapping,
    /// The program's stack, which stores a frame record for each running call, for the session (see
    /// `Interpreter.pushFrame`).
    stack,

    /// The origins made once per session, keyed so a second use finds the first allocation.
    pub const Named = union(enum) {
        nav: Nav,
        uav: Index,
        comptime_field: Index,
        function: Index,
    };
};

/// A run of bytes as memory stores them: each byte's value, whether it is defined, and the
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

    /// A copy of `data`, every byte defined.
    pub fn fromDefined(allocator: std.mem.Allocator, data: []const u8) Error!Bytes {
        var bytes: Bytes = try .init(allocator, data.len);
        @memcpy(bytes.data, data);
        bytes.setDefined(0, data.len, true);
        return bytes;
    }

    /// Lengthens the run to `len` bytes, the new ones undefined.
    pub fn grow(bytes: *Bytes, allocator: std.mem.Allocator, len: u64) Error!void {
        const len_old = bytes.data.len;
        assert(len >= len_old);

        bytes.data = try allocator.realloc(bytes.data, @intCast(len));
        try bytes.defined.resize(allocator, @intCast(len), false);
        @memset(bytes.data[len_old..], 0xaa);
    }

    /// The `len` bytes at `offset` as a new run.
    pub fn slice(bytes: Bytes, allocator: std.mem.Allocator, offset: u64, len: u64) Error!Bytes {
        var result: Bytes = try .init(allocator, len);
        try result.copy(allocator, 0, bytes, offset, len);
        return result;
    }

    /// Copies `len` bytes of `source` at `source_offset` to `offset`, with their definedness and
    /// the provenance of the pointers stored in them.
    pub fn copy(
        bytes: *Bytes,
        allocator: std.mem.Allocator,
        offset: u64,
        source: Bytes,
        source_offset: u64,
        len: u64,
    ) Error!void {
        assert(offset + len <= bytes.data.len);
        assert(source_offset + len <= source.data.len);
        const start: usize = @intCast(offset);
        const source_start: usize = @intCast(source_offset);
        const count: usize = @intCast(len);
        @memmove(bytes.data[start..][0..count], source.data[source_start..][0..count]);
        for (0..count) |index| {
            bytes.defined.setValue(start + index, source.defined.isSet(source_start + index));
        }

        bytes.clearProvenance(offset, len);
        var entries = source.provenance.iterator();
        while (entries.next()) |entry| {
            const pointer_offset = entry.key_ptr.*;
            if (pointer_offset < source_offset or pointer_offset >= source_offset + len) continue;
            const copied_offset = offset + (pointer_offset - source_offset);
            try bytes.provenance.put(allocator, copied_offset, entry.value_ptr.*);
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
        const range: std.bit_set.Range =
            .{ .start = @intCast(offset), .end = @intCast(offset + len) };
        bytes.defined.setRangeValue(range, defined);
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

/// A pointer as the interpreter stores it: the address and the allocation it was made from.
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
        if (!allocation.live) continue;
        allocation.bytes.deinit(memory.gpa);
        allocation.mapped.deinit(memory.gpa);
    }
    memory.allocations.deinit(memory.gpa);
    memory.named.deinit(memory.gpa);
    for (memory.journal.values()) |*saved| saved.deinit(memory.gpa);
    memory.journal.deinit(memory.gpa);
    memory.function_table.deinit(memory.gpa);
}

/// `func`'s index in the function table, which compiled wasm uses as a function's address. Entries
/// are numbered from 1, in the order the program first takes each function's address, so 0 stays
/// the null pointer, as the linker numbers `__indirect_function_table` (see `link.Wasm.Flush`).
/// The entries are all below `first_address`, where nothing else is placed.
pub fn tableIndex(memory: *Memory, func: Index) Error!u64 {
    const position = std.mem.findScalar(Index, memory.function_table.items, func) orelse
        position: {
            try memory.function_table.append(memory.gpa, func);
            break :position memory.function_table.items.len - 1;
        };
    const index = position + 1;
    // ! A table past the addresses below the first allocation would collide with them.
    if (index >= first_address) return error.OutOfMemory;
    return index;
}

/// The function at `address` in the function table, if there is an entry there (see
/// `tableIndex`).
pub fn tableFunction(memory: *Memory, address: u64) ?Index {
    if (address == 0 or address > memory.function_table.items.len) return null;
    return memory.function_table.items[@intCast(address - 1)];
}

/// Frees every allocation and starts addresses over, as a session does when its lines are removed.
pub fn reset(memory: *Memory) void {
    memory.deinit();
    memory.* = .init(memory.gpa);
}

/// A new allocation of `size` undefined bytes, at the next address `alignment` allows.
pub fn allocate(
    memory: *Memory,
    origin: Origin,
    size: u64,
    alignment: Alignment,
) Error!Allocation.Id {
    const address = alignment.forward(memory.next_address);
    memory.next_address = address + @max(size, 1) + guardAfter(origin);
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

/// A new mapping of `size` zero bytes, every one mapped and defined, as the operating system hands
/// out fresh pages, at the next free address that `alignment` allows. Returns null when the mapping
/// would take the mapped bytes past `mapped_bytes_max` or the host is out of memory, as the
/// operating system's map fails.
pub fn map(memory: *Memory, size: u64, alignment: Alignment) ?Allocation.Id {
    assert(size > 0);
    assert(memory.mapped_bytes <= mapped_bytes_max);
    if (size > mapped_bytes_max - memory.mapped_bytes) return null;

    const id = memory.allocate(.mapping, size, alignment) catch |err| switch (err) {
        error.OutOfMemory => return null,
        error.IllegalBehavior => unreachable,
    };
    const allocation = memory.get(id);
    allocation.mapped = std.bit_set.Dynamic.initFull(memory.gpa, @intCast(size)) catch {
        allocation.bytes.deinit(memory.gpa);
        allocation.live = false;
        return null;
    };
    @memset(allocation.bytes.data, 0);
    allocation.bytes.setDefined(0, size, true);

    memory.mapped_bytes += size;
    return id;
}

/// Unmaps the `len` bytes at `address` from the mappings that contain them. A mapping whose last
/// mapped byte goes is freed, and its address stays reserved, so a pointer to it reads as
/// dangling. Fails with `error.NotMapping`, changing nothing, when a live allocation other than a
/// mapping contains a byte of the range.
pub fn unmap(memory: *Memory, address: u64, len: u64) (Error || error{NotMapping})!void {
    assert(len > 0);
    const end = address + len;
    const first = memory.firstEndingAfter(address);

    for (memory.allocations.items[first..]) |allocation| {
        if (allocation.address >= end) break;
        if (allocation.live and allocation.origin != .mapping) return error.NotMapping;
    }

    for (first..memory.allocations.items.len) |index| {
        const allocation = &memory.allocations.items[index];
        if (allocation.address >= end) break;
        if (!allocation.live) continue;

        try memory.journalChange(@fromBackingInt(@intCast(index)));
        const start = @max(address, allocation.address) - allocation.address;
        const stop = @min(end, allocation.address + allocation.size) - allocation.address;
        memory.unmapBytes(allocation, start, stop);
    }
}

/// Unmaps a mapping's bytes from `start` up to `stop`, and frees the mapping once none of its bytes
/// stays mapped.
fn unmapBytes(memory: *Memory, allocation: *Allocation, start: u64, stop: u64) void {
    assert(allocation.origin == .mapping);
    assert(allocation.live);
    assert(start < stop and stop <= allocation.size);

    const mapped_before = allocation.mapped.count();
    allocation.mapped.setRangeValue(.{ .start = @intCast(start), .end = @intCast(stop) }, false);
    memory.mapped_bytes -= mapped_before - allocation.mapped.count();
    allocation.bytes.setDefined(start, stop - start, false);
    allocation.bytes.clearProvenance(start, stop - start);

    if (allocation.mapped.findFirstSet() != null) return;
    allocation.bytes.deinit(memory.gpa);
    allocation.mapped.deinit(memory.gpa);
    allocation.live = false;
}

/// Grows the mapping `id` in place to `size` bytes, the new ones mapped zero bytes, as `map` gives
/// them. Returns false when another allocation follows it, or when growing would take the mapped
/// bytes past `mapped_bytes_max`.
pub fn extend(memory: *Memory, id: Allocation.Id, size: u64) Error!bool {
    const allocation = memory.get(id);
    assert(allocation.origin == .mapping);
    assert(allocation.live);
    assert(size > allocation.size);

    if (@backingInt(id) + 1 != memory.allocations.items.len) return false;
    const growth = size - allocation.size;
    if (growth > mapped_bytes_max - memory.mapped_bytes) return false;

    try memory.journalChange(id);
    const size_old = allocation.size;
    try allocation.bytes.grow(memory.gpa, size);
    try allocation.mapped.resize(memory.gpa, @intCast(size), true);
    @memset(allocation.bytes.data[@intCast(size_old)..], 0);
    allocation.bytes.setDefined(size_old, size - size_old, true);
    allocation.size = size;
    memory.next_address = allocation.address + size + guardAfter(allocation.origin);

    memory.mapped_bytes += growth;
    return true;
}

pub fn get(memory: *Memory, id: Allocation.Id) *Allocation {
    return &memory.allocations.items[@backingInt(id)];
}

/// The allocation whose bytes, or the position one past them, contain `address`. Allocations are
/// placed at growing addresses, so the table is sorted.
pub fn find(memory: *Memory, address: u64) ?Allocation.Id {
    const items = memory.allocations.items;
    const after = std.sort.partitionPoint(Allocation, items, address, startsAtOrBefore);
    if (after == 0) return null;
    const candidate = after - 1;
    if (!items[candidate].contains(address)) return null;
    return @fromBackingInt(@intCast(candidate));
}

/// The index of the first allocation whose bytes end after `address`. Allocations are placed at
/// growing addresses and never overlap, so their ends are sorted too.
fn firstEndingAfter(memory: *Memory, address: u64) usize {
    return std.sort.partitionPoint(Allocation, memory.allocations.items, address, endsAtOrBefore);
}

fn startsAtOrBefore(address: u64, allocation: Allocation) bool {
    return allocation.address <= address;
}

fn endsAtOrBefore(address: u64, allocation: Allocation) bool {
    return allocation.address + allocation.size <= address;
}

/// The `len` bytes `pointer` addresses, copied into a run in `allocator`, after `resolve` checks
/// the access.
pub fn load(memory: *Memory, allocator: std.mem.Allocator, pointer: Pointer, len: u64) Error!Bytes {
    if (len == 0) return .init(allocator, 0);
    const place = try memory.resolve(pointer, len, .read);
    return memory.get(place.id).bytes.slice(allocator, place.offset, len);
}

/// The data of the `len` bytes `pointer` addresses, after `resolve` checks the access, as memory
/// stores it: undefined bytes are what Debug fills them with. Valid until memory next changes.
pub fn view(memory: *Memory, pointer: Pointer, len: u64) Error![]const u8 {
    if (len == 0) return &.{};
    const place = try memory.resolve(pointer, len, .read);
    return memory.get(place.id).bytes.data[@intCast(place.offset)..][0..@intCast(len)];
}

/// Writes `data` where `pointer` addresses, defined and carrying no pointers, after `resolve`
/// checks the access.
pub fn storeData(memory: *Memory, pointer: Pointer, data: []const u8) Error!void {
    if (data.len == 0) return;
    const place = try memory.resolve(pointer, data.len, .write);
    const bytes = &memory.get(place.id).bytes;
    @memcpy(bytes.data[@intCast(place.offset)..][0..data.len], data);
    bytes.setDefined(place.offset, data.len, true);
    bytes.clearProvenance(place.offset, data.len);
}

/// Stores `bytes` where `pointer` addresses, after `resolve` checks the access.
pub fn store(memory: *Memory, pointer: Pointer, bytes: Bytes) Error!void {
    if (bytes.data.len == 0) return;
    const place = try memory.resolve(pointer, bytes.data.len, .write);
    try memory.get(place.id).bytes.copy(memory.gpa, place.offset, bytes, 0, bytes.data.len);
}

/// The allocation `pointer` reaches and the offset of its address there, after checking that the
/// allocation is live and has `len` bytes from that offset. A pointer without provenance
/// resolves by address. A write is also checked against the constants' read-only bytes.
pub fn resolve(
    memory: *Memory,
    pointer: Pointer,
    len: u64,
    access: enum { read, write },
) Error!struct { id: Allocation.Id, offset: u64 } {
    const id = pointer.allocation orelse
        memory.find(pointer.address) orelse
        return error.IllegalBehavior;
    const allocation = memory.get(id);
    if (!allocation.live) return error.IllegalBehavior;
    if (pointer.address < allocation.address) return error.IllegalBehavior;
    const offset = pointer.address - allocation.address;
    if (offset + len > allocation.size) return error.IllegalBehavior;
    if (!allocation.isMapped(offset, len)) return error.IllegalBehavior;
    if (access == .write) switch (allocation.origin) {
        // ? A run's frame records end with the run, so a failed run leaves the stack as it is.
        .local, .stack => {},
        .global, .mapping => try memory.journalChange(id),
        .constant, .function => return error.IllegalBehavior,
    };
    return .{ .id = id, .offset = offset };
}

/// Records a live global's or mapping's state before the running line first changes it. A mapping
/// the line made itself goes when the line fails, so it has nothing to record.
fn journalChange(memory: *Memory, id: Allocation.Id) Error!void {
    const allocation = memory.get(id);
    assert(allocation.live);
    if (allocation.origin == .mapping and @backingInt(id) >= memory.run_first_allocation) return;

    const entry = try memory.journal.getOrPut(memory.gpa, id);
    if (entry.found_existing) return;
    errdefer memory.journal.swapRemoveAt(entry.index);

    var bytes = try allocation.bytes.slice(memory.gpa, 0, allocation.size);
    errdefer bytes.deinit(memory.gpa);
    entry.value_ptr.* = .{ .bytes = bytes, .mapped = try allocation.mapped.clone(memory.gpa) };
}

/// Starts a line's run, which the allocations made from here on belong to.
pub fn startRun(memory: *Memory) void {
    assert(memory.journal.count() == 0);
    memory.run_first_allocation = @intCast(memory.allocations.items.len);
}

/// Ends a line's run. A run that failed puts every global and mapping it changed back as it was,
/// mapped bytes included, and frees every mapping it made.
pub fn endRun(memory: *Memory, succeeded: bool) void {
    for (memory.journal.keys(), memory.journal.values()) |id, *saved| {
        if (succeeded) saved.deinit(memory.gpa) else memory.restore(id, saved.*);
    }
    memory.journal.clearRetainingCapacity();

    if (succeeded) return;
    for (memory.allocations.items[memory.run_first_allocation..]) |*allocation| {
        if (allocation.origin != .mapping or !allocation.live) continue;
        memory.mapped_bytes -= allocation.mapped.count();
        allocation.bytes.deinit(memory.gpa);
        allocation.mapped.deinit(memory.gpa);
        allocation.live = false;
    }
}

/// Puts the allocation `id` back as `saved` stores it, taking ownership of `saved`.
fn restore(memory: *Memory, id: Allocation.Id, saved: Saved) void {
    const allocation = memory.get(id);
    if (allocation.live) {
        memory.mapped_bytes -= allocation.mapped.count();
        allocation.bytes.deinit(memory.gpa);
        allocation.mapped.deinit(memory.gpa);
    }

    allocation.live = true;
    allocation.bytes = saved.bytes;
    allocation.mapped = saved.mapped;
    allocation.size = saved.bytes.data.len;
    memory.mapped_bytes += allocation.mapped.count();
}
