//! Windows' interface as the interpreter emulates it (see `os`). A Windows program reaches the
//! operating system through the functions ntdll exports, which the interpreter services by name,
//! and finds its own process through the thread and process environment blocks, which it reads
//! through a register the architecture sets aside (see `environment_block_reads`). The
//! interpreter builds those blocks in the program's memory the first time the program reads them,
//! with the session's standard input, output and error as the process's standard handles, an empty
//! environment, and the REPL's working directory as the process's current directory.
//!
//! The types come from `std.os.windows`, which describes the host; a session's target is the host
//! (see `Session.standUp`), so they describe the target too. A call the interpreter doesn't serve
//! stops the run, naming the function.

const std = @import("std");
const builtin = @import("builtin");
const os = @import("../os.zig");

const windows = std.os.windows;
const NTSTATUS = windows.NTSTATUS;
const Parameters = windows.RTL_USER_PROCESS_PARAMETERS;

/// The reads of the environment blocks std makes on the host architecture (see
/// `std.os.windows.teb` and `std.os.windows.peb`), or null on an architecture whose reads the
/// interpreter doesn't emulate. On x86_64 `gs` points to the thread block, which stores its own
/// address at 0x30 and the process block's at 0x60.
const environment_block_reads: ?struct { teb: []const u8, peb: []const u8 } =
    switch (builtin.cpu.arch) {
        .x86_64 => .{ .teb = "movq %%gs:0x30, %[ptr]", .peb = "movq %%gs:0x60, %[ptr]" },
        else => null,
    };

/// Windows' interface as the interpreter emulates it.
pub const host: os.Host = .{
    .State = State,
    .Signal = null,
    .Syscall = null,
    .exitStatusName = exitStatusName,
    .assembly = assembly,
    .call = call,
    .fault = fault,
    .hostClose = hostClose,
    .addPreopens = addPreopens,
    .takeHandler = null,
    .endHandler = null,
};

/// Where the program's environment blocks are, once the program first reads one.
pub const State = struct {
    environment_blocks: ?EnvironmentBlocks = null,
};

/// The addresses of the thread environment block and the process environment block, which the
/// interpreter builds in one mapping of the program's memory.
pub const EnvironmentBlocks = struct {
    teb: u64,
    peb: u64,
};

/// The program's descriptor for the REPL's working directory, which the process parameters name
/// as the current directory (see `addPreopens`), so relative paths resolve as they do for the
/// REPL.
const current_directory_descriptor = 3;

/// Returns the address of the environment block `source` reads, building the blocks on the first
/// read (see `environment_block_reads`); any other assembly stops the run.
fn assembly(
    context: os.Context,
    source: []const u8,
    outputs: []const []const u8,
    inputs: []const os.Operand,
) os.Error!u64 {
    _ = outputs;
    _ = inputs;
    const reads = environment_block_reads orelse return os.stopAssembly(context, source);
    const trimmed = std.mem.trim(u8, source, " \t\r\n");
    const is_teb_read = std.mem.eql(u8, trimmed, reads.teb);
    const is_peb_read = std.mem.eql(u8, trimmed, reads.peb);
    if (!is_teb_read and !is_peb_read) return os.stopAssembly(context, source);

    const blocks = try environmentBlocks(context);
    return if (is_teb_read) blocks.teb else blocks.peb;
}

/// The program's environment blocks, built in a new mapping on the first call. The thread block
/// points to itself and to the process block; the process block points to the process parameters
/// and to the lock std takes around reading the environment (`FastPebLock`); the parameters name
/// the standard handles (see `descriptorHandle`), the current directory, and an environment block
/// made of its terminating 0 alone. Every other field is 0.
fn environmentBlocks(context: os.Context) os.Error!EnvironmentBlocks {
    const state = &context.process.state;
    if (state.environment_blocks) |blocks| return blocks;

    const Lock = windows.RTL_CRITICAL_SECTION;
    const peb_offset = offsetAfter(0, windows.TEB, windows.PEB);
    const parameters_offset = offsetAfter(peb_offset, windows.PEB, Parameters);
    const lock_offset = offsetAfter(parameters_offset, Parameters, Lock);
    const environment_offset = offsetAfter(lock_offset, Lock, u16);
    const size = environment_offset + @sizeOf(u16);
    const page_size = std.heap.page_size_min;
    const mapped_size = std.mem.alignForward(usize, size, page_size);
    const id = context.memory.map(mapped_size, .fromByteUnits(page_size)) orelse {
        return error.OutOfMemory;
    };
    const base = context.memory.get(id).address;

    const bytes = try context.arena.alloc(u8, size);
    @memset(bytes, 0);
    const self_offset = @offsetOf(windows.TEB, "NtTib") + @offsetOf(windows.NT_TIB, "Self");
    putWord(bytes, self_offset, base);
    putWord(bytes, @offsetOf(windows.TEB, "ProcessEnvironmentBlock"), base + peb_offset);
    const parameters_field = peb_offset + @offsetOf(windows.PEB, "ProcessParameters");
    putWord(bytes, parameters_field, base + parameters_offset);
    putWord(bytes, peb_offset + @offsetOf(windows.PEB, "FastPebLock"), base + lock_offset);
    putWord(bytes, parameters_offset + @offsetOf(Parameters, "hStdInput"), descriptorHandle(0));
    putWord(bytes, parameters_offset + @offsetOf(Parameters, "hStdOutput"), descriptorHandle(1));
    putWord(bytes, parameters_offset + @offsetOf(Parameters, "hStdError"), descriptorHandle(2));
    const current_directory_handle_offset = parameters_offset +
        @offsetOf(Parameters, "CurrentDirectory") + @offsetOf(windows.CURDIR, "Handle");
    const current_directory_handle = descriptorHandle(current_directory_descriptor);
    putWord(bytes, current_directory_handle_offset, current_directory_handle);
    const environment_field = parameters_offset + @offsetOf(Parameters, "Environment");
    putWord(bytes, environment_field, base + environment_offset);
    // ? The mapping was made writable above, and the program hasn't run since.
    const written = try os.userWrite(context, base, bytes);
    std.debug.assert(written);

    const blocks: EnvironmentBlocks = .{ .teb = base, .peb = base + peb_offset };
    state.environment_blocks = blocks;
    return blocks;
}

/// The offset of a `Next` placed after the `Previous` at `offset`, aligned as `Next` requires.
fn offsetAfter(offset: usize, comptime Previous: type, comptime Next: type) usize {
    return std.mem.alignForward(usize, offset + @sizeOf(Previous), @alignOf(Next));
}

fn putWord(bytes: []u8, offset: usize, word: u64) void {
    std.mem.writeInt(u64, bytes[offset..][0..8], word, .little);
}

/// The handle the program sees for its descriptor `fd`: a multiple of 4 above 0, as Windows numbers
/// handles.
fn descriptorHandle(fd: u64) u64 {
    return (fd + 1) * 4;
}

/// The descriptor a handle from `descriptorHandle` stands for, or null for any other handle.
fn handleDescriptor(handle: u64) ?u64 {
    if (handle == 0 or handle % 4 != 0) return null;
    return handle / 4 - 1;
}

/// The handle of the REPL's own process that the program's `handle` stands for: a file or
/// directory the program opened, or the working directory. Null for standard input, output and
/// error, which are the session's, and for a handle the program doesn't have.
fn hostHandle(context: os.Context, handle: u64) ?windows.HANDLE {
    const fd = handleDescriptor(handle) orelse return null;
    const descriptor = context.process.files.get(fd) orelse return null;
    return switch (descriptor) {
        .input, .output => null,
        .host, .preopen => |host_handle| host_handle,
    };
}

/// The ntdll functions the interpreter provides, named as ntdll exports them.
const Function = enum {
    NtAllocateVirtualMemory,
    NtClose,
    NtCreateFile,
    NtDeviceIoControlFile,
    NtFreeVirtualMemory,
    NtReadFile,
    NtWriteFile,
    RtlEnterCriticalSection,
    RtlExitUserProcess,
    RtlLeaveCriticalSection,
};

/// How many arguments `function` takes, as `std.os.windows.ntdll` declares it.
fn argumentCount(function: Function) usize {
    return switch (function) {
        .NtClose,
        .RtlEnterCriticalSection,
        .RtlExitUserProcess,
        .RtlLeaveCriticalSection,
        => 1,
        .NtFreeVirtualMemory => 4,
        .NtAllocateVirtualMemory => 6,
        .NtReadFile, .NtWriteFile => 9,
        .NtDeviceIoControlFile => 10,
        .NtCreateFile => 11,
    };
}

/// Calls the ntdll function `name` with `arguments`, and returns the word it returns, an
/// `NTSTATUS`. Any other function stops the run.
fn call(
    context: os.Context,
    library: ?[]const u8,
    name: []const u8,
    arguments: []const u64,
) os.Error!u64 {
    const library_name = library orelse return os.stopFunction(context, name);
    if (!std.mem.eql(u8, library_name, "ntdll")) return os.stopFunction(context, name);
    const function = std.meta.stringToEnum(Function, name) orelse {
        return os.stopFunction(context, name);
    };
    if (arguments.len != argumentCount(function)) return os.stopFunction(context, name);

    const args = arguments;
    const status: NTSTATUS = switch (function) {
        .NtAllocateVirtualMemory => try allocateVirtualMemory(context, args[1], args[3]),
        .NtClose => close(context, args[0]),
        .NtCreateFile => try createFile(context, name, args),
        .NtDeviceIoControlFile => try deviceIoControlFile(context, args[4]),
        .NtFreeVirtualMemory => try freeVirtualMemory(context, args[1], args[2]),
        .NtReadFile => try readFile(context, name, args),
        .NtWriteFile => try writeFile(context, name, args),
        // ? A run is single-threaded, so a lock is free whenever the program takes it.
        .RtlEnterCriticalSection, .RtlLeaveCriticalSection => .SUCCESS,
        .RtlExitUserProcess => return exitUserProcess(context, args[0]),
    };
    return @backingInt(status);
}

/// `NtCreateFile`: opens the file the object attributes name for the REPL's own process, with
/// their root directory translated to the REPL's handle (see `hostHandle`) and the name copied
/// out of the program's memory, and stores the new descriptor's handle at `FileHandle`. Extended
/// attributes, security descriptors and quality of service mean what Windows says they mean, so
/// they stop the run.
fn createFile(context: os.Context, name: []const u8, arguments: []const u64) os.Error!NTSTATUS {
    const file_handle = arguments[0];
    const desired_access: u32 = @truncate(arguments[1]);
    const object_attributes = arguments[2];
    const io_status_block = arguments[3];
    const allocation_size = arguments[4];
    const file_attributes: u32 = @truncate(arguments[5]);
    const share_access: u32 = @truncate(arguments[6]);
    const create_disposition: u32 = @truncate(arguments[7]);
    const create_options: u32 = @truncate(arguments[8]);
    const ea_buffer = arguments[9];
    if (ea_buffer != 0) return os.stopFunction(context, name);

    const Attributes = windows.OBJECT.ATTRIBUTES;
    const attributes_size = @sizeOf(Attributes);
    const attributes_bytes = try os.userBytes(context, object_attributes, attributes_size) orelse
        return .ACCESS_VIOLATION;
    var attributes = std.mem.bytesToValue(Attributes, attributes_bytes);
    if (attributes.SecurityDescriptor != null or attributes.SecurityQualityOfService != null) {
        return os.stopFunction(context, name);
    }
    if (attributes.RootDirectory) |root_directory| {
        attributes.RootDirectory = hostHandle(context, @intFromPtr(root_directory)) orelse
            return .INVALID_HANDLE;
    }
    var object_name: windows.UNICODE_STRING = undefined;
    if (attributes.ObjectName) |program_object_name| {
        const object_name_address = @intFromPtr(program_object_name);
        const object_name_bytes =
            try os.userBytes(context, object_name_address, @sizeOf(windows.UNICODE_STRING)) orelse
            return .ACCESS_VIOLATION;
        object_name = std.mem.bytesToValue(windows.UNICODE_STRING, object_name_bytes);
        if (object_name.Buffer) |program_path| {
            const path_bytes =
                try os.userBytes(context, @intFromPtr(program_path), object_name.Length) orelse
                return .ACCESS_VIOLATION;
            const path = try context.arena.alloc(u16, object_name.Length / 2);
            @memcpy(std.mem.sliceAsBytes(path), path_bytes[0 .. path.len * 2]);
            object_name.Buffer = path.ptr;
            object_name.MaximumLength = object_name.Length;
        }
        attributes.ObjectName = &object_name;
    }
    var size: windows.LARGE_INTEGER = undefined;
    if (!try loadLargeInteger(context, allocation_size, &size)) return .ACCESS_VIOLATION;
    const size_pointer: ?*const windows.LARGE_INTEGER = if (allocation_size == 0) null else &size;

    var handle: windows.HANDLE = undefined;
    var io_status: windows.IO_STATUS_BLOCK = undefined;
    const status = windows.ntdll.NtCreateFile(
        &handle,
        @bitCast(desired_access),
        &attributes,
        &io_status,
        size_pointer,
        @bitCast(file_attributes),
        @bitCast(share_access),
        @fromBackingInt(create_disposition),
        @bitCast(create_options),
        null,
        0,
    );
    if (status != .SUCCESS) return writeIoStatus(context, io_status_block, status, 0);

    const fd = context.process.files.add(.{ .host = handle }) orelse {
        hostClose(handle);
        return .TOO_MANY_OPENED_FILES;
    };
    if (!try storeWord(context, file_handle, descriptorHandle(fd))) {
        context.process.files.remove(fd);
        hostClose(handle);
        return .ACCESS_VIOLATION;
    }
    return writeIoStatus(context, io_status_block, status, io_status.Information);
}

/// `NtReadFile`: standard input reads as the end of a pipe nobody writes to; a file the program
/// opened reads through the REPL's handle into a buffer of the REPL's own, which is then copied
/// to the program's buffer. An event, an APC routine or a key asks for an asynchronous or locked
/// read, which stops the run.
fn readFile(context: os.Context, name: []const u8, arguments: []const u64) os.Error!NTSTATUS {
    const handle, const io_status_block, const buffer, const length, const byte_offset =
        try transferArguments(context, name, arguments);

    const fd = handleDescriptor(handle) orelse return .INVALID_HANDLE;
    const descriptor = context.process.files.get(fd) orelse return .INVALID_HANDLE;
    const host_handle = switch (descriptor) {
        .input => return writeIoStatus(context, io_status_block, .PIPE_BROKEN, 0),
        .output => return .ACCESS_DENIED,
        .host, .preopen => |host_handle| host_handle,
    };
    var offset: windows.LARGE_INTEGER = undefined;
    if (!try loadLargeInteger(context, byte_offset, &offset)) return .ACCESS_VIOLATION;
    const offset_pointer: ?*const windows.LARGE_INTEGER = if (byte_offset == 0) null else &offset;
    const host_buffer = try os.hostReadBuffer(context, buffer, length) orelse
        return .ACCESS_VIOLATION;
    defer context.memory.gpa.free(host_buffer);
    var io_status: windows.IO_STATUS_BLOCK = undefined;
    const status = windows.ntdll.NtReadFile(
        host_handle,
        null,
        null,
        null,
        &io_status,
        host_buffer.ptr,
        length,
        offset_pointer,
        null,
    );
    if (status != .SUCCESS) return writeIoStatus(context, io_status_block, status, 0);

    try os.copyHostRead(context, buffer, host_buffer[0..io_status.Information]);
    return writeIoStatus(context, io_status_block, status, io_status.Information);
}

/// `NtWriteFile`: writes to standard output and error, or through the REPL's handle to a file the
/// program opened, storing the bytes written in the `IO_STATUS_BLOCK`. Standard input can't be
/// written. An event, an APC routine or a key asks for an asynchronous or locked write, which
/// stops the run.
fn writeFile(context: os.Context, name: []const u8, arguments: []const u64) os.Error!NTSTATUS {
    const handle, const io_status_block, const buffer, const length, const byte_offset =
        try transferArguments(context, name, arguments);

    const fd = handleDescriptor(handle) orelse return .INVALID_HANDLE;
    const descriptor = context.process.files.get(fd) orelse return .INVALID_HANDLE;
    const data = try os.userBytes(context, buffer, length) orelse return .ACCESS_VIOLATION;
    switch (descriptor) {
        .input => return .ACCESS_DENIED,
        .output => {
            const written = os.output(context, data) orelse return .DISK_FULL;
            return writeIoStatus(context, io_status_block, .SUCCESS, written);
        },
        .host, .preopen => |host_handle| {
            var offset: windows.LARGE_INTEGER = undefined;
            if (!try loadLargeInteger(context, byte_offset, &offset)) return .ACCESS_VIOLATION;
            const offset_pointer: ?*const windows.LARGE_INTEGER =
                if (byte_offset == 0) null else &offset;
            var io_status: windows.IO_STATUS_BLOCK = undefined;
            const status = windows.ntdll.NtWriteFile(
                host_handle,
                null,
                null,
                null,
                &io_status,
                data.ptr,
                length,
                offset_pointer,
                null,
            );
            const information = if (status == .SUCCESS) io_status.Information else 0;
            return writeIoStatus(context, io_status_block, status, information);
        },
    }
}

/// The arguments `NtReadFile` and `NtWriteFile` share, in the order ntdll declares them: the file
/// handle, the `IO_STATUS_BLOCK`'s address, the buffer's address and length, and the address of
/// the byte offset, 0 for the file's current position. An event, an APC routine or a key asks for
/// an asynchronous or locked transfer, which stops the run.
fn transferArguments(
    context: os.Context,
    name: []const u8,
    arguments: []const u64,
) os.Error!struct { u64, u64, u64, u32, u64 } {
    const event = arguments[1];
    const apc_routine = arguments[2];
    const key = arguments[8];
    if (event != 0 or apc_routine != 0 or key != 0) return os.stopFunction(context, name);
    return .{ arguments[0], arguments[4], arguments[5], @truncate(arguments[6]), arguments[7] };
}

/// `NtDeviceIoControlFile`: the program's handles are pipes, so every control request fails as it
/// fails for a device that doesn't take it, which std reads as a handle that isn't a console (see
/// `std.Io.Threaded.isTty`).
fn deviceIoControlFile(context: os.Context, io_status_block: u64) os.Error!NTSTATUS {
    return writeIoStatus(context, io_status_block, .INVALID_DEVICE_REQUEST, 0);
}

/// Stores `status` and `information` in the `IO_STATUS_BLOCK` at `address`, and returns `status`,
/// or `ACCESS_VIOLATION` when the block isn't writable.
fn writeIoStatus(
    context: os.Context,
    address: u64,
    status: NTSTATUS,
    information: u64,
) os.Error!NTSTATUS {
    var bytes: [@sizeOf(windows.IO_STATUS_BLOCK)]u8 = @splat(0);
    std.mem.writeInt(u32, bytes[0..4], @backingInt(status), .little);
    putWord(&bytes, @offsetOf(windows.IO_STATUS_BLOCK, "Information"), information);
    if (!try os.userWrite(context, address, &bytes)) return .ACCESS_VIOLATION;
    return status;
}

/// `NtClose`: closes the program's descriptor a handle stands for.
fn close(context: os.Context, handle: u64) NTSTATUS {
    const fd = handleDescriptor(handle) orelse return .INVALID_HANDLE;
    const descriptor = context.process.files.get(fd) orelse return .INVALID_HANDLE;
    switch (descriptor) {
        .input, .output, .preopen => {},
        .host => |host_handle| hostClose(host_handle),
    }
    context.process.files.remove(fd);
    return .SUCCESS;
}

/// `NtAllocateVirtualMemory`: a null base address maps new pages of zero bytes, and stores where in
/// `*base_address` and how many bytes in `*region_size`. A base address in memory the program
/// mapped commits or resets pages the interpreter's memory already has, so it succeeds as it is.
fn allocateVirtualMemory(
    context: os.Context,
    base_address: u64,
    region_size: u64,
) os.Error!NTSTATUS {
    const base = try loadWord(context, base_address) orelse return .ACCESS_VIOLATION;
    const size = try loadWord(context, region_size) orelse return .ACCESS_VIOLATION;
    if (base != 0) {
        const id = context.memory.find(base) orelse return .INVALID_PARAMETER;
        const allocation = context.memory.get(id).*;
        if (!allocation.live or base + size > allocation.address + allocation.size) {
            return .INVALID_PARAMETER;
        }
        return .SUCCESS;
    }

    const page_size = std.heap.page_size_min;
    if (size == 0) return .INVALID_PARAMETER;
    const mapped_size = std.mem.alignForward(u64, size, page_size);
    const id = context.memory.map(mapped_size, .fromByteUnits(page_size)) orelse {
        return .NO_MEMORY;
    };
    const address = context.memory.get(id).address;
    if (!try storeWord(context, base_address, address)) return .ACCESS_VIOLATION;
    if (!try storeWord(context, region_size, mapped_size)) return .ACCESS_VIOLATION;
    return .SUCCESS;
}

/// `NtFreeVirtualMemory`: releases the `*region_size` bytes at `*base_address`, or the whole
/// mapping there when the size is 0, and stores the bytes released in `*region_size`.
fn freeVirtualMemory(context: os.Context, base_address: u64, region_size: u64) os.Error!NTSTATUS {
    const base = try loadWord(context, base_address) orelse return .ACCESS_VIOLATION;
    var size = try loadWord(context, region_size) orelse return .ACCESS_VIOLATION;
    if (size == 0) {
        const id = context.memory.find(base) orelse return .INVALID_PARAMETER;
        const allocation = context.memory.get(id).*;
        if (allocation.address != base) return .INVALID_PARAMETER;
        size = allocation.size;
    }
    context.memory.unmap(base, size) catch |err| switch (err) {
        // ? The range contains memory the program didn't map, such as a global or a function's
        // code, which the interpreter's memory can't take away.
        error.NotMapping => return error.Unsupported,
        error.OutOfMemory, error.IllegalBehavior => |other| return other,
    };
    if (!try storeWord(context, region_size, size)) return .ACCESS_VIOLATION;
    return .SUCCESS;
}

/// `RtlExitUserProcess`: the program's process ends with its exit status, and so does the run.
fn exitUserProcess(context: os.Context, status: u64) os.Error {
    context.process.stop = .{ .exited = @truncate(status) };
    return error.Terminated;
}

/// The word the program's memory stores at `address`, or null when it isn't in its memory.
fn loadWord(context: os.Context, address: u64) os.Error!?u64 {
    const bytes = try os.userBytes(context, address, 8) orelse return null;
    return std.mem.readInt(u64, bytes[0..8], .little);
}

/// Copies the `LARGE_INTEGER` at `address` to `storage`, for a pointer argument that ntdll reads,
/// such as a byte offset. A null `address` copies nothing. Returns false when the integer isn't in
/// the program's memory.
fn loadLargeInteger(
    context: os.Context,
    address: u64,
    storage: *windows.LARGE_INTEGER,
) os.Error!bool {
    if (address == 0) return true;
    storage.* = @bitCast(try loadWord(context, address) orelse return false);
    return true;
}

/// Stores `word` at `address`, returning false when the program can't write there.
fn storeWord(context: os.Context, address: u64, word: u64) os.Error!bool {
    var bytes: [8]u8 = undefined;
    std.mem.writeInt(u64, &bytes, word, .little);
    return os.userWrite(context, address, &bytes);
}

/// A process that reaches each `kind` raises an exception it doesn't handle, so Windows ends it
/// with the exception's code as its exit status: `STATUS_STACK_OVERFLOW`, `@trap()`'s
/// `STATUS_ILLEGAL_INSTRUCTION`, and `@breakpoint()`'s `STATUS_BREAKPOINT`.
fn fault(context: os.Context, kind: os.Fault) os.Error {
    const status: NTSTATUS = switch (kind) {
        .stack_overflow => .STACK_OVERFLOW,
        .trap => .ILLEGAL_INSTRUCTION,
        .breakpoint => .BREAKPOINT,
    };
    context.process.stop = .{ .exited = @backingInt(status) };
    return error.Terminated;
}

/// The `NTSTATUS` name of an exit status with warning or error severity, the top two bits of an
/// `NTSTATUS`: the code of an exception that ended the process (see `fault`). A status of lower
/// severity is the program's own exit code, which doesn't have a name.
fn exitStatusName(status: u32) ?[]const u8 {
    const severity = status >> 30;
    if (severity < 0b10) return null;
    return std.enums.tagName(NTSTATUS, @fromBackingInt(status));
}

fn hostClose(host_handle: std.Io.File.Handle) void {
    _ = windows.ntdll.NtClose(host_handle);
}

/// A Windows process starts with standard input, output and error, and with the REPL's working
/// directory as its current directory, which the program's descriptor shares with the REPL.
fn addPreopens(files: *os.Files) void {
    const working_directory = windows.peb().ProcessParameters.CurrentDirectory.Handle;
    files.descriptors[current_directory_descriptor] = .{ .preopen = working_directory };
}
