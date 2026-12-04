//! The CPU architecture the interpreted code runs on, as the interpreter presents it: the
//! architecture's own instructions, and how its code addresses functions.
//!
//! A session's target is the host (see `Session.standUp`), so the host's architecture is the one
//! presented (see `current`). What depends on an operating system as well, such as Linux's system
//! call instruction on x86_64, lives with that operating system (see `os`), as std places it (see
//! `std.os.linux.x86_64`).

const std = @import("std");
const builtin = @import("builtin");
const compiler = @import("compiler");
const os = @import("os.zig");
const Memory = @import("Memory.zig");

const Index = compiler.InternPool.Index;

pub const wasm = @import("arch/wasm.zig");

/// What an architecture presents the interpreted code. Each architecture that differs from the
/// default builds one, so a function missing or of the wrong type fails to compile where the
/// architecture builds it. An instruction the architecture lacks is null; Sema accepts it only on a
/// target that has it.
pub const Architecture = struct {
    /// `@wasmMemorySize`: the size, in pages, of linear memory 0.
    memorySize: ?fn (memory: *const Memory) u64 = null,
    /// `@wasmMemoryGrow`: grows linear memory 0 by `delta` pages, and returns its size before, or
    /// -1 when it can't grow.
    memoryGrow: ?fn (memory: *Memory, delta: u64) i64 = null,
    /// The address a pointer to `func` stores, on an architecture whose code addresses functions
    /// apart from memory. Null addresses a function by its code's allocation (see
    /// `layout.namedAllocation`).
    functionAddress: ?fn (memory: *Memory, func: Index) Memory.Error!u64 = null,
    /// The function at an address `functionAddress` gave, null when there isn't one.
    functionAt: ?fn (memory: *const Memory, address: u64) ?Index = null,
    /// Whether code can read the return address its call leaves. Where it can't, `@returnAddress`
    /// is 0, and so is the return address a frame record stores.
    has_return_address: bool = true,
    /// Whether a call pushes a frame record, the caller's frame address and the return address,
    /// which a frame pointer chain walks (see `Interpreter.pushFrame`).
    has_frame_record: bool = true,
};

/// The host architecture (see `Architecture`).
pub const current: Architecture = switch (builtin.cpu.arch) {
    .wasm32, .wasm64 => wasm.architecture,
    else => .{},
};

/// The size, in pages, of the linear memory `index`, as the architecture measures it (see
/// `Architecture.memorySize`).
pub fn memorySize(context: os.Context, index: u32) os.Error!u64 {
    try expectMemory(context, index);
    const memorySizeFn = current.memorySize orelse unreachable;
    return memorySizeFn(context.memory);
}

/// Grows the linear memory `index` by `delta` pages, and returns its size before, or -1 as a word
/// when it can't grow, as the architecture grows it (see `Architecture.memoryGrow`).
pub fn memoryGrow(context: os.Context, index: u32, delta: u64) os.Error!u64 {
    try expectMemory(context, index);
    const memoryGrowFn = current.memoryGrow orelse unreachable;
    return @bitCast(memoryGrowFn(context.memory, delta));
}

/// Fails, stopping the run, unless `index` names the one linear memory, memory 0.
fn expectMemory(context: os.Context, index: u32) os.Error!void {
    if (index == 0) return;
    context.process.stop = .{ .memory = index };
    return error.Unsupported;
}

test {
    _ = wasm;
}
