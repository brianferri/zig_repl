//! Written beside every session's source as its own file, which the session's root file imports. It
//! declares the write intrinsic the host services and an `Io` whose stderr writes funnel, byte by
//! byte, through that intrinsic, which the root file re-exports as `std.Options.debug_io` so
//! `std.debug.print` reaches the session sink. The `Io` runs on the runtime plane, under the
//! interpreter: std's print machinery buffers and locks in ways comptime folding cannot carry.

/// The ABI symbol for the write intrinsic: the host interns and matches it, the `extern` below
/// declares it. One name the dispatch derives from, kept beside the declaration it must match.
pub const write_byte_symbol = "__repl_write_byte";

pub extern fn __repl_write_byte(fd: i64, byte: u8) void;

pub const std_options_debug_io = struct {
    const std = @import("std");
    const Io = std.Io;

    const stderr_file: Io.File = .{
        .handle = 2,
        .flags = .{ .nonblocking = false },
    };

    var writer_storage: Io.File.Writer = undefined;

    fn emit(bytes: []const u8) void {
        for (bytes) |b| __repl_write_byte(2, b);
    }

    fn writeVec(
        header: []const u8,
        data: []const []const u8,
        splat: usize,
    ) usize {
        var n: usize = 0;

        emit(header);

        n += header.len;
        if (data.len > 0) {
            for (data[0 .. data.len - 1]) |bytes| {
                emit(bytes);
                n += bytes.len;
            }

            const last = data[data.len - 1];
            var i: usize = 0;
            while (i < splat) : (i += 1) emit(last);
            n += last.len * splat;
        }
        return n;
    }

    fn operate(_: ?*anyopaque, op: Io.Operation) Io.Cancelable!Io.Operation.Result {
        switch (op) {
            .file_write_streaming => |o| return .{
                .file_write_streaming = writeVec(o.header, o.data, o.splat),
            },
            else => return Io.failing.vtable.operate(null, op),
        }
    }

    fn lockStderr(_: ?*anyopaque, _: ?Io.Terminal.Mode) Io.Cancelable!Io.LockedStderr {
        writer_storage = Io.File.Writer.initStreaming(stderr_file, io, &.{});
        return .{
            .file_writer = &writer_storage,
            .terminal_mode = .no_color,
        };
    }

    fn unlockStderr(_: ?*anyopaque) void {
        writer_storage.interface.flush() catch {};
    }

    fn swapCancelProtection(_: ?*anyopaque, _: Io.CancelProtection) Io.CancelProtection {
        return .unblocked;
    }

    const vtable: Io.VTable = blk: {
        var v = Io.failing.vtable.*;
        v.lockStderr = lockStderr;
        v.unlockStderr = unlockStderr;
        v.operate = operate;
        v.swapCancelProtection = swapCancelProtection;
        break :blk v;
    };

    const io: Io = .{
        .userdata = null,
        .vtable = &vtable,
    };
}.io;

/// The ABI symbols for the page intrinsics, which map and unmap the blocks of the session's page
/// allocator (see `os`).
pub const page_map_symbol = "__repl_page_map";
pub const page_unmap_symbol = "__repl_page_unmap";

pub extern fn __repl_page_map(len: usize, alignment: usize) ?[*]u8;
pub extern fn __repl_page_unmap(memory: [*]u8, len: usize) void;

/// The session's page allocator, which the root file re-exports where `std.heap.page_allocator`
/// reads it. Each allocation is a block of the interpreter's memory, mapped and unmapped through the
/// page intrinsics. A block keeps its size, so a buffer that grows moves to a new block (see
/// `std.mem.Allocator.noResize`).
pub const os = struct {
    pub const heap = struct {
        pub const page_allocator: Allocator = .{ .ptr = undefined, .vtable = &vtable };

        const Allocator = @import("std").mem.Allocator;
        const Alignment = @import("std").mem.Alignment;

        const vtable: Allocator.VTable = .{
            .alloc = alloc,
            .resize = Allocator.noResize,
            .remap = Allocator.noRemap,
            .free = free,
        };

        fn alloc(_: *anyopaque, len: usize, alignment: Alignment, _: usize) ?[*]u8 {
            return __repl_page_map(len, alignment.toByteUnits());
        }

        fn free(_: *anyopaque, memory: []u8, _: Alignment, _: usize) void {
            __repl_page_unmap(memory.ptr, memory.len);
        }
    };
};

/// The session's panic handler, which the root file re-exports where `std.lang.panic` reads it (see
/// the language reference's "Panic Handler"). `std.debug.FullPanic` keeps the formatted safety
/// panics; the message reaches the session sink through `std_options_debug_io`, and `@trap` then
/// stops the run, which has no process to exit.
pub const panic = @import("std").debug.FullPanic(struct {
    fn panic(message: []const u8, first_trace_addr: ?usize) noreturn {
        _ = first_trace_addr;
        @import("std").debug.print("panic: {s}\n", .{message});
        @trap();
    }
}.panic);
