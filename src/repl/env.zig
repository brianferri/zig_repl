//! The host environment the session runs the compiler against: its `Io`, its cache and lib
//! directories, and its analysis thread pool.
//!
//! `std.Io.Threaded` serves every target. On wasm it runs single threaded over the WASI preview1
//! syscalls; there the session uses one thread, and its directories come from the WASI preopens the
//! host supplies. Each operation switches on the target inline, so the session sees one interface.

const std = @import("std");
const builtin = @import("builtin");
const compiler = @import("compiler");
const Io = std.Io;

const is_wasm = builtin.target.cpu.arch.isWasm();

// The compiler's per-thread id table is process-global: one table serves the eval session and every
// codegen compile in the process. It is allocated once from a process-global allocator so its lifetime
// is the process, not a session's gpa -- which a per-test allocator would otherwise outlive as a leak.
var id_table_allocated: bool = false;

/// The process-lifetime allocator for the target, chosen as the compiler's own `main` chooses its
/// root allocator (see `main.main`).
const process_allocator = if (builtin.os.tag == .wasi)
    std.heap.wasm_allocator
else if (builtin.link_libc)
    std.heap.c_allocator
else
    std.heap.smp_allocator;

pub const Environment = struct {
    gpa: std.mem.Allocator,
    io_impl: std.Io.Threaded,

    pub fn init(gpa: std.mem.Allocator) Environment {
        return .{ .gpa = gpa, .io_impl = .init(gpa, .{}) };
    }

    pub fn deinit(self: *Environment) void {
        self.io_impl.deinit();
    }

    pub fn io(self: *Environment) Io {
        return self.io_impl.io();
    }

    /// Closes the directories `directories` opened. On wasm they are the host's preopens, which
    /// every session and compile in the process shares, so they stay open.
    pub fn closeDirectories(self: *Environment, dirs: *std.zig.Directories) void {
        if (is_wasm) return;
        dirs.deinit(self.io());
    }

    /// Prepares the compiler's analysis and codegen concurrency: bounds the pool to `thread_limit`
    /// (counting out the main thread) and brings up the process-global thread-id table the async
    /// work reads. On wasm the pool is one thread, so only the id table is set up.
    pub fn prepareThreads(self: *Environment, thread_limit: usize) !void {
        std.debug.assert(thread_limit >= 1);
        if (!is_wasm) {
            const limit: Io.Limit = .limited(thread_limit - 1);
            self.io_impl.setAsyncLimit(limit);
            self.io_impl.concurrent_limit = limit;
        }
        if (!id_table_allocated) {
            try compiler.Zcu.PerThread.Id.allocate(process_allocator, @max(thread_limit, 2));
            id_table_allocated = true;
        }
    }

    pub fn directories(
        self: *Environment,
        arena: std.mem.Allocator,
        zig_lib: []const u8,
        cache_dir: []const u8,
        environ_map: *std.process.Environ.Map,
        cwd: []const u8,
    ) !std.zig.Directories {
        return .init(arena, self.io(), .{
            // ? On WASI there is no ambient filesystem; the lib and cache are host preopens,
            // looked up by name (`/lib`, `/cache`). Native opens the override paths directly.
            .override_zig_lib = if (is_wasm) null else zig_lib,
            .override_global_cache = if (is_wasm) null else cache_dir,
            .build_root = null,
            .local_cache_strat = .global,
            .preopens = if (is_wasm) try std.process.Preopens.init(arena) else undefined,
            .self_exe_path = if (is_wasm) {} else ".",
            .environ_map = environ_map,
            .cwd = cwd,
        });
    }
};
