//! The interpreter's own functions, which a program calls as external functions of the module
//! `interpreter`. They return what a process reads from its own debug information (see
//! `std.debug.SelfInfo`), which only the interpreter knows: which function and source location an
//! address of the program's code belongs to.
//!
//! The session's `repl` module declares these functions and builds the program's `SelfInfo` on
//! them (see `Session.repl_module_name`).

const std = @import("std");
const compiler = @import("compiler");
const os = @import("os.zig");
const Body = @import("Body.zig");
const air_source = @import("../front.zig").air_source;

const PerThread = compiler.Zcu.PerThread;

/// The module the interpreter's functions are imported from.
pub const module = "interpreter";

/// What the functions reach: the compilation, the program's memory and process, and the bodies
/// whose instructions the program's code spans.
pub const Context = struct {
    pt: PerThread,
    os: os.Context,
    bodies: *const Body.Map,
};

/// Where `resolveAddress` describes an address: the lengths of the function's name, its module's
/// name and its file's path, which it writes in that order, and the 1-based line and column, which
/// are 0 when the instruction's position is unknown. The `repl` module declares the same struct.
pub const Location = extern struct {
    name_len: usize,
    module_len: usize,
    file_len: usize,
    line: u32,
    column: u32,
};

/// The functions the interpreter provides, named as the module exports them.
const Function = enum { resolveAddress };

/// Calls the interpreter function `name` with `arguments`, and returns the word it returns.
pub fn call(context: Context, name: []const u8, arguments: []const u64) os.Error!u64 {
    const function = std.meta.stringToEnum(Function, name) orelse return unsupported(context, name);
    switch (function) {
        .resolveAddress => {
            if (arguments.len != 4) return unsupported(context, name);
            const resolved = try resolveAddress(
                context,
                arguments[0],
                arguments[1],
                arguments[2],
                arguments[3],
            );
            return @intFromBool(resolved);
        },
    }
}

/// `resolveAddress(address, text, text_len, location) bool`: describes the instruction of the
/// program's code at `address`, writing as much of the function's name, its module's name and its
/// file's path as fit in the `text_len` bytes at `text`, and the full lengths and the position at
/// `location` (see `Location`). Returns false when `address` isn't in the program's code, or when
/// `text` or `location` isn't writable.
fn resolveAddress(
    context: Context,
    address: u64,
    text: u64,
    text_len: u64,
    location: u64,
) os.Error!bool {
    const memory = context.os.memory;
    const id = memory.find(address) orelse return false;
    const allocation = memory.get(id).*;
    const func = switch (allocation.origin) {
        .function => |func| func,
        .local, .global, .constant, .mapping, .stack => return false,
    };
    const body = context.bodies.get(func) orelse return false;
    const inst = address - allocation.address;
    if (inst >= body.air.instructions.len) return false;

    const zcu = context.pt.zcu;
    const ip = &zcu.intern_pool;
    const arena = context.os.arena;
    const name = ip.getNav(zcu.funcInfo(func).owner_nav).fqn.toSlice(ip);
    const sources = try air_source.airSources(arena, zcu, null, func, body.air, body.air_origins);

    var module_name: []const u8 = "";
    var file_path: []const u8 = "";
    var line: u32 = 0;
    var column: u32 = 0;
    if (sources[@intCast(inst)]) |source| {
        const file = zcu.fileByIndex(source.file);
        if (file.mod) |file_module| module_name = file_module.fully_qualified_name;
        file_path = try std.fmt.allocPrint(arena, "{f}", .{file.path.fmt(zcu.comp)});
        // ? A file that can't be read leaves the location's line 0, as std prints a frame whose
        // source it can't read.
        if (file.getSource(zcu)) |file_source| {
            const position = std.zig.findLineColumn(file_source, source.span.lo);
            line = @intCast(position.line + 1);
            column = @intCast(position.column + 1);
        } else |err| switch (err) {
            error.OutOfMemory => |oom| return oom,
            else => {},
        }
    }

    const described = try std.mem.concat(arena, u8, &.{ name, module_name, file_path });
    const written = described[0..@min(described.len, text_len)];
    if (!try os.userWrite(context.os, text, written)) return false;
    const located: Location = .{
        .name_len = name.len,
        .module_len = module_name.len,
        .file_len = file_path.len,
        .line = line,
        .column = column,
    };
    return os.userWrite(context.os, location, std.mem.asBytes(&located));
}

fn unsupported(context: Context, name: []const u8) os.Error {
    context.os.process.stop = .{ .function = name };
    return error.Unsupported;
}
