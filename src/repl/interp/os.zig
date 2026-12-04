//! The operating system the interpreted code runs on, as the interpreter presents it.
//!
//! A session's target is the host (see `Session.standUp`), so std's code reaches the host's own
//! interface: the system call instruction on Linux, and WASI's imported functions and linear memory
//! in the browser. The interpreter services each request against its memory and the session's
//! output, so std runs unchanged.
//!
//! A request the interpreter doesn't emulate faithfully stops the run, and the stop names it (see
//! `Stop`).

const std = @import("std");
const builtin = @import("builtin");
const compiler = @import("compiler");
const Memory = @import("Memory.zig");

const assert = std.debug.assert;

pub const linux = @import("os/linux.zig");
pub const wasi = @import("os/wasi.zig");
pub const windows = @import("os/windows.zig");
pub const wasm = @import("os/wasm.zig");
pub const Files = @import("os/Files.zig");

/// An operating system's interface as the interpreter emulates it. Each host builds one, so a
/// function missing or of the wrong type fails to compile where the host builds it.
pub const Host = struct {
    /// What the host stores for a process besides its descriptors, which a failed run puts back
    /// (see `Process.state`).
    State: type,
    /// The enum naming the host's signals, for a stop's message, or null.
    Signal: ?type,
    /// The enum naming the host's system calls, for a stop's message, or null.
    Syscall: ?type,
    /// The name of an exit status the host gives a process it ends itself, for a stop's message,
    /// or null for every status.
    exitStatusName: ?fn (status: u32) ?[]const u8,
    /// Runs inline assembly, returning the word its result output binds.
    assembly: fn (
        context: Context,
        source: []const u8,
        outputs: []const []const u8,
        inputs: []const Operand,
    ) Error!u64,
    /// Calls the external function `name`, imported from `library` when the declaration names
    /// one, and returns the word it returns.
    call: fn (
        context: Context,
        library: ?[]const u8,
        name: []const u8,
        arguments: []const u64,
    ) Error!u64,
    /// Ends the run as the host ends a process at `kind`.
    fault: fn (context: Context, kind: Fault) Error,
    /// Closes a descriptor of the REPL's own process, which a program's descriptor stood for.
    hostClose: fn (host_fd: std.Io.File.Handle) void,
    /// Opens the directories a new process starts with besides standard input, output and error.
    addPreopens: fn (files: *Files) void,
    /// Takes the next call the host makes into the program as it returns to it from a request,
    /// such as a signal handler, or null when there isn't one; null for a host that doesn't make
    /// such calls.
    takeHandler: ?fn (context: Context) Error!?HandlerCall,
    /// Ends a call `takeHandler` gave, once the program's function returns.
    endHandler: ?fn (context: Context, call: HandlerCall) Error!void,
};

/// A call the host makes into the program: the function at `address` with the first
/// `argument_count` of `arguments`, and the word the host takes back when it returns (see
/// `Host.endHandler`).
pub const HandlerCall = struct {
    address: u64,
    arguments: [3]u64,
    argument_count: u2,
    restore: u64,
};

/// The host's interface. A session's target is the host (see `Session.standUp`), so the host's
/// operating system decides which interface the program reaches.
const host: Host = switch (builtin.os.tag) {
    .linux => linux.host,
    .wasi => wasi.host,
    .windows => windows.host,
    else => unsupported.host,
};

/// The interface of a host whose requests the interpreter doesn't emulate: every one stops the run.
const unsupported = struct {
    const host: Host = .{
        .State = struct {},
        .Signal = null,
        .Syscall = null,
        .exitStatusName = null,
        .assembly = unsupported.assembly,
        .call = unsupported.call,
        .fault = unsupported.fault,
        .hostClose = unsupported.hostClose,
        .addPreopens = unsupported.addPreopens,
        .takeHandler = null,
        .endHandler = null,
    };

    fn assembly(
        context: Context,
        source: []const u8,
        outputs: []const []const u8,
        inputs: []const Operand,
    ) Error!u64 {
        _ = outputs;
        _ = inputs;
        return stopAssembly(context, source);
    }

    fn call(
        context: Context,
        library: ?[]const u8,
        name: []const u8,
        arguments: []const u64,
    ) Error!u64 {
        _ = library;
        _ = arguments;
        return stopFunction(context, name);
    }

    fn fault(context: Context, kind: Fault) Error {
        _ = context;
        _ = kind;
        return error.Trap;
    }

    fn hostClose(host_fd: std.Io.File.Handle) void {
        _ = host_fd;
        // ? A program's file system calls stop the run on this host, so it never opens a
        // descriptor for the program.
        unreachable;
    }

    fn addPreopens(files: *Files) void {
        _ = files;
    }
};

/// A CPU architecture's instructions the interpreter emulates against the program's memory. Each
/// architecture with such instructions builds one, so an instruction missing or of the wrong type
/// fails to compile where the architecture builds it. An instruction the architecture lacks is
/// null; Sema accepts it only on a target that has it, and a session's target is the host.
pub const Architecture = struct {
    /// `@wasmMemorySize`: the size, in pages, of linear memory 0.
    memorySize: ?fn (memory: *const Memory) u64,
    /// `@wasmMemoryGrow`: grows linear memory 0 by `delta` pages, and returns its size before, or
    /// -1 when it can't grow.
    memoryGrow: ?fn (memory: *Memory, delta: u64) i64,
};

/// The host architecture's instructions (see `Architecture`).
const architecture: Architecture = switch (builtin.cpu.arch) {
    .wasm32, .wasm64 => wasm.architecture,
    else => .{ .memorySize = null, .memoryGrow = null },
};

/// What a program did that ends its run as the operating system ends the process: overflowing its
/// stack, `@trap()`, or `@breakpoint()` without a debugger.
pub const Fault = enum { stack_overflow, trap, breakpoint };

pub const Error = Memory.Error || error{
    /// The program ended itself, or a signal ended it (see `Process.stop`).
    Terminated,
    /// The program asked for something the interpreter doesn't emulate (see `Process.stop`).
    Unsupported,
    /// A wasm engine stopped the program, as it does at `@trap()` and at what it can't run.
    Trap,
};

/// The interpreted program's process: where its standard output and standard error go, the files
/// it has open, and why its last run stopped short.
pub const Process = struct {
    /// The session's output, where standard output and standard error go.
    output: ?*std.Io.Writer = null,
    /// The descriptors the program opened, each standing for one of the REPL's own.
    files: Files = .{},
    /// What the host stores for the process besides its descriptors, such as Linux's signals (see
    /// `Host.State`).
    state: host.State = .{},
    /// The state as the running line found it, which a failed run puts back.
    state_before_run: host.State = .{},
    /// Why the running line's run stopped before it finished, set with `error.Terminated` or
    /// `error.Unsupported`.
    stop: ?Stop = null,

    /// Closes every file the program has open, as the operating system does when a process ends.
    pub fn deinit(process: *Process, gpa: std.mem.Allocator) void {
        process.closeAll();
        process.files.deinit(gpa);
    }

    /// Gives the program a new process's files and state, as a session does when its lines are
    /// removed: standard input, output and error, the REPL's preopened directories, and the
    /// host's state for a new process, such as every signal unblocked with its default action.
    pub fn reset(process: *Process) void {
        process.closeAll();
        process.state = .{};
    }

    /// Closes every file the program has open, and opens standard input, output and error and the
    /// REPL's preopened directories again. A WASI process reaches its files through the directories
    /// its host preopened for it, which the program shares with the REPL at the same numbers.
    pub fn closeAll(process: *Process) void {
        for (process.files.descriptors) |slot| {
            const descriptor = slot orelse continue;
            switch (descriptor) {
                .input, .output, .preopen => {},
                .host => |host_fd| host.hostClose(host_fd),
            }
        }
        process.files.descriptors = Files.initial;
        host.addPreopens(&process.files);
    }

    /// Starts a line's run.
    pub fn startRun(process: *Process) void {
        process.stop = null;
        process.files.startRun();
        process.state_before_run = process.state;
    }

    /// Ends a line's run. A run that succeeded closes the files whose close it deferred (see
    /// `Files.closes_deferred`). A run that failed puts the host's state and the descriptor table
    /// back as it found them, closing every file it opened, as the globals that could name them
    /// are back as they were.
    pub fn endRun(process: *Process, succeeded: bool) void {
        const files = &process.files;
        defer files.closes_deferred.clearRetainingCapacity();
        if (succeeded) {
            for (files.closes_deferred.items) |deferred| host.hostClose(deferred.host);
            return;
        }

        process.state = process.state_before_run;
        for (files.descriptors, files.descriptors_before_run) |slot, before| {
            const descriptor = slot orelse continue;
            const found_open = if (before) |found| std.meta.eql(found, descriptor) else false;
            switch (descriptor) {
                .input, .output, .preopen => {},
                .host => |host_fd| if (!found_open) host.hostClose(host_fd),
            }
        }
        files.descriptors = files.descriptors_before_run;
        // ? The files the line closed are still open on their host descriptors.
        for (files.closes_deferred.items) |deferred| {
            files.descriptors[deferred.fd] = .{ .host = deferred.host };
        }
    }
};

/// Why a run stopped before its line finished.
pub const Stop = union(enum) {
    /// The program exited with this status, as wide as the host's exit status: 8 bits on Linux, 32
    /// on WASI and Windows.
    exited: u32,
    /// The signal with this number terminated the program.
    signaled: u32,
    /// The program made the system call with this number in a way the interpreter doesn't emulate.
    syscall: u64,
    /// The program ran this assembly, which the interpreter doesn't run.
    assembly: []const u8,
    /// The program ran an instruction with this tag, which the interpreter doesn't run.
    instruction: compiler.Air.Inst.Tag,
    /// The program called this external function, which the operating system doesn't provide.
    function: []const u8,
    /// The program used the linear memory with this index; a wasm32-wasi process has only memory 0.
    memory: u32,

    pub fn format(stop: Stop, writer: *std.Io.Writer) std.Io.Writer.Error!void {
        switch (stop) {
            .exited => |status| {
                try writer.print("the program exited with status {d}", .{status});
                if (host.exitStatusName) |exitStatusName| if (exitStatusName(status)) |name| {
                    try writer.print(" ({s})", .{name});
                };
            },
            .signaled => |number| {
                try writer.print("the program was terminated by signal {d}", .{number});
                if (host.Signal) |Signal| if (std.enums.fromInt(Signal, number)) |signal| {
                    try writer.print(" (SIG{t})", .{signal});
                };
            },
            .syscall => |number| {
                try writer.print("the interpreter doesn't emulate system call {d}", .{number});
                if (host.Syscall) |Syscall| if (std.enums.fromInt(Syscall, number)) |syscall| {
                    try writer.print(" ({t}) as called", .{syscall});
                };
            },
            .assembly => |source| {
                try writer.print("the interpreter doesn't run the assembly `{s}`", .{source});
            },
            .instruction => |tag| {
                try writer.print("the interpreter doesn't run the instruction `{t}`", .{tag});
            },
            .function => |name| {
                const message = "the operating system doesn't provide the function `{s}`";
                try writer.print(message, .{name});
            },
            .memory => |index| {
                try writer.print("the process doesn't have linear memory {d}", .{index});
            },
        }
    }
};

/// What a request reaches: the program's memory and its process, and the running line's arena,
/// which allocates what a request loads from memory.
pub const Context = struct {
    memory: *Memory,
    process: *Process,
    arena: std.mem.Allocator,
};

/// The `len` bytes the program's memory stores at `address`, valid until memory next changes, or
/// null when `Memory.view` finds them outside the mapped bytes of one live allocation, where the
/// operating system would fault.
pub fn userBytes(context: Context, address: u64, len: u64) Memory.Error!?[]const u8 {
    const pointer: Memory.Pointer = .{ .allocation = null, .address = address };
    return context.memory.view(pointer, len) catch |err| switch (err) {
        error.IllegalBehavior => return null,
        error.OutOfMemory => |other| return other,
    };
}

/// A NUL-terminated string the program passes, such as a path, read from its memory.
pub const UserString = union(enum) {
    string: [:0]const u8,
    /// The string's bytes run outside the mapped bytes of one live allocation before its NUL.
    fault,
    /// The string runs `len_max` bytes without a NUL.
    too_long,
};

/// The NUL-terminated string at `address`, of at most `len_max` bytes before its NUL.
pub fn userString(context: Context, address: u64, len_max: u64) Memory.Error!UserString {
    const id = context.memory.find(address) orelse return .fault;
    const allocation = context.memory.get(id).*;
    if (!allocation.live or address >= allocation.address + allocation.size) return .fault;

    const available = allocation.address + allocation.size - address;
    const len_read = @min(available, len_max + 1);
    const bytes = try userBytes(context, address, len_read) orelse return .fault;
    const len = std.mem.indexOfScalar(u8, bytes, 0) orelse {
        return if (available > len_max) .too_long else .fault;
    };
    return .{ .string = try context.arena.dupeSentinel(u8, bytes[0..len], 0) };
}

/// Writes `data` into the program's memory at `address`, defined and carrying no pointers. Returns
/// false, writing nothing, when `Memory.storeData` finds the bytes outside the mapped bytes of one
/// live, writable allocation, where the operating system would fault.
pub fn userWrite(context: Context, address: u64, data: []const u8) Memory.Error!bool {
    const pointer: Memory.Pointer = .{ .allocation = null, .address = address };
    context.memory.storeData(pointer, data) catch |err| switch (err) {
        error.IllegalBehavior => return false,
        error.OutOfMemory => |other| return other,
    };
    return true;
}

/// Whether the `len` bytes at `address` are mapped bytes of one live allocation the program may
/// write, where the operating system would write them.
pub fn userWritable(context: Context, address: u64, len: u64) Memory.Error!bool {
    if (len == 0) return true;
    const pointer: Memory.Pointer = .{ .allocation = null, .address = address };
    _ = context.memory.resolve(pointer, len, .write) catch |err| switch (err) {
        error.IllegalBehavior => return false,
        error.OutOfMemory => |other| return other,
    };
    return true;
}

/// The `len` buffer descriptions the program passes at `address`, or null when they aren't all in
/// its memory. A session's target is the host, so they are laid out as `std.posix.iovec_const`.
/// Owned by the caller.
pub fn programIovecs(
    context: Context,
    address: u64,
    len: u64,
) Memory.Error!?[]std.posix.iovec_const {
    const gpa = context.memory.gpa;
    const entries = try gpa.alloc(std.posix.iovec_const, @intCast(len));
    errdefer gpa.free(entries);
    for (entries, 0..) |*entry, index| {
        const entry_address = address + index * @sizeOf(std.posix.iovec_const);
        const entry_size = @sizeOf(std.posix.iovec_const);
        const bytes = try userBytes(context, entry_address, entry_size) orelse {
            gpa.free(entries);
            return null;
        };
        entry.* = std.mem.bytesToValue(std.posix.iovec_const, bytes);
    }
    return entries;
}

/// The program's `len` buffers at `address` as descriptions of the bytes its memory stores, for a
/// host write to read, or null when they aren't all in its memory. Valid until memory next
/// changes; owned by the caller.
pub fn hostWriteIovecs(
    context: Context,
    address: u64,
    len: u64,
) Memory.Error!?[]std.posix.iovec_const {
    const gpa = context.memory.gpa;
    const iovecs = try programIovecs(context, address, len) orelse return null;
    errdefer gpa.free(iovecs);
    for (iovecs) |*iovec| {
        const data = try userBytes(context, @intFromPtr(iovec.base), iovec.len) orelse {
            gpa.free(iovecs);
            return null;
        };
        iovec.* = .{ .base = data.ptr, .len = data.len };
    }
    return iovecs;
}

/// Buffers of the REPL's own, as long as each of `program_iovecs`, for a host read to fill and
/// `copyRead` to copy into the program's buffers, or null when a program buffer isn't writable,
/// where the operating system faults. Freed with `freeHostReadIovecs`.
pub fn hostReadIovecs(
    context: Context,
    program_iovecs: []const std.posix.iovec_const,
) Memory.Error!?[]std.posix.iovec {
    for (program_iovecs) |program_iovec| {
        const address = @intFromPtr(program_iovec.base);
        if (!try userWritable(context, address, program_iovec.len)) return null;
    }

    const gpa = context.memory.gpa;
    const host_iovecs = try gpa.alloc(std.posix.iovec, program_iovecs.len);
    var buffers_len: usize = 0;
    errdefer {
        for (host_iovecs[0..buffers_len]) |host_iovec| gpa.free(host_iovec.base[0..host_iovec.len]);
        gpa.free(host_iovecs);
    }
    for (program_iovecs, host_iovecs) |program_iovec, *host_iovec| {
        const buffer = try gpa.alloc(u8, program_iovec.len);
        host_iovec.* = .{ .base = buffer.ptr, .len = buffer.len };
        buffers_len += 1;
    }
    return host_iovecs;
}

pub fn freeHostReadIovecs(context: Context, host_iovecs: []std.posix.iovec) void {
    const gpa = context.memory.gpa;
    for (host_iovecs) |host_iovec| gpa.free(host_iovec.base[0..host_iovec.len]);
    gpa.free(host_iovecs);
}

/// A buffer of the REPL's own, `len` bytes long, for a host read to fill and `copyHostRead` to
/// copy into the program's `len` bytes at `address`, or null when those bytes aren't writable,
/// where the operating system faults. Freed with the memory's `gpa`.
pub fn hostReadBuffer(context: Context, address: u64, len: u64) Memory.Error!?[]u8 {
    if (!try userWritable(context, address, len)) return null;
    return try context.memory.gpa.alloc(u8, @intCast(len));
}

/// Copies the bytes a host call put in a buffer of the REPL's own to the program's bytes at
/// `address`, which were checked writable before the call (see `hostReadBuffer`).
pub fn copyHostRead(context: Context, address: u64, bytes: []const u8) Memory.Error!void {
    // ? The bytes were checked writable before the host call, and the program hasn't run since.
    const written = try userWrite(context, address, bytes);
    assert(written);
}

/// Copies the `read` bytes a host read put in `host_iovecs` into the program's buffers, in order.
pub fn copyRead(
    context: Context,
    program_iovecs: []const std.posix.iovec_const,
    host_iovecs: []const std.posix.iovec,
    read: usize,
) Memory.Error!void {
    var remaining = read;
    for (program_iovecs, host_iovecs) |program_iovec, host_iovec| {
        if (remaining == 0) break;
        const len = @min(remaining, host_iovec.len);
        // ? `hostReadIovecs` checked each buffer writable, and the program hasn't run since.
        const address = @intFromPtr(program_iovec.base);
        const written = try userWrite(context, address, host_iovec.base[0..len]);
        assert(written);
        remaining -= len;
    }
}

/// What writing the program's buffers to the session's output took: the bytes, and why it stopped
/// before the last buffer, when it did.
pub const OutputWrite = struct {
    written: u64,
    stopped: ?enum { fault, full },
};

/// Writes each of the program's buffers to the session's output in turn (see `output`). It stops
/// at a buffer outside the program's memory, at a full output, and after a buffer the output took
/// only part of.
pub fn writeOutput(
    context: Context,
    program_iovecs: []const std.posix.iovec_const,
) Memory.Error!OutputWrite {
    var written: u64 = 0;
    for (program_iovecs) |program_iovec| {
        if (program_iovec.len == 0) continue;
        const address = @intFromPtr(program_iovec.base);
        const data = try userBytes(context, address, program_iovec.len) orelse {
            return .{ .written = written, .stopped = .fault };
        };
        const accepted = output(context, data) orelse {
            return .{ .written = written, .stopped = .full };
        };
        written += accepted;
        if (accepted < data.len) break;
    }
    return .{ .written = written, .stopped = null };
}

/// Writes `bytes` to the session's output, where standard output and standard error go, and returns
/// how many it took, or null when the session's output is full, where a full device fails.
pub fn output(context: Context, bytes: []const u8) ?u64 {
    const writer = context.process.output.?;
    return writer.write(bytes) catch null;
}

/// An inline assembly input: its constraint, such as `{rax}`, and the word it binds.
pub const Operand = struct {
    constraint: []const u8,
    value: u64,
};

/// Runs inline assembly against the operating system, returning the word its result output binds,
/// as the host runs it (see `host`).
pub fn assembly(
    context: Context,
    target: *const std.Target,
    source: []const u8,
    outputs: []const []const u8,
    inputs: []const Operand,
) Error!u64 {
    // ? A session's target is the host (see `Session.standUp`), so the host's interface is the one
    // ? the program reaches.
    assert(target.os.tag == builtin.os.tag);
    assert(target.cpu.arch == builtin.cpu.arch);
    return host.assembly(context, source, outputs, inputs);
}

/// Calls the external function `name`, imported from the module `library` when the declaration
/// names one, with its arguments as words, and returns the word it returns, as the host provides
/// it (see `host`).
pub fn call(
    context: Context,
    target: *const std.Target,
    library: ?[]const u8,
    name: []const u8,
    arguments: []const u64,
) Error!u64 {
    // ? A session's target is the host (see `Session.standUp`).
    assert(target.os.tag == builtin.os.tag);
    assert(target.cpu.arch == builtin.cpu.arch);
    return host.call(context, library, name, arguments);
}

/// Ends the run as the host ends a process at `kind` (see `host`).
pub fn fault(context: Context, kind: Fault) Error {
    return host.fault(context, kind);
}

/// The next call the host makes into the program as it returns from a request (see
/// `Host.takeHandler`).
pub fn takeHandler(context: Context) Error!?HandlerCall {
    const take = host.takeHandler orelse return null;
    return take(context);
}

/// Ends a call `takeHandler` gave (see `Host.endHandler`).
pub fn endHandler(context: Context, call_ended: HandlerCall) Error!void {
    // ? Only a host with `takeHandler` gives calls to end.
    const end = host.endHandler.?;
    return end(context, call_ended);
}

/// Stops the run at assembly the interpreter doesn't run.
pub fn stopAssembly(context: Context, source: []const u8) Error {
    context.process.stop = .{ .assembly = source };
    return error.Unsupported;
}

/// Stops the run at an external function the operating system doesn't provide.
pub fn stopFunction(context: Context, name: []const u8) Error {
    context.process.stop = .{ .function = name };
    return error.Unsupported;
}

/// The size, in pages, of the linear memory `index`, as the architecture measures it (see
/// `Architecture.memorySize`).
pub fn memorySize(context: Context, index: u32) Error!u64 {
    try expectMemory(context, index);
    const memorySizeFn = architecture.memorySize orelse unreachable;
    return memorySizeFn(context.memory);
}

/// Grows the linear memory `index` by `delta` pages, and returns its size before, or -1 as a word
/// when it can't grow, as the architecture grows it (see `Architecture.memoryGrow`).
pub fn memoryGrow(context: Context, index: u32, delta: u64) Error!u64 {
    try expectMemory(context, index);
    const memoryGrowFn = architecture.memoryGrow orelse unreachable;
    return @bitCast(memoryGrowFn(context.memory, delta));
}

/// Fails, stopping the run, unless `index` names the one linear memory, memory 0.
fn expectMemory(context: Context, index: u32) Error!void {
    if (index == 0) return;
    context.process.stop = .{ .memory = index };
    return error.Unsupported;
}
