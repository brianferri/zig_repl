//! The `repl` module of every session: what the interpreter provides the program, which the
//! session's root file imports as `@import("repl")`.

/// Takes an expression line's value. The session writes an expression line as a function that
/// passes the expression here (see `InputShape.ExpressionSource`), and the interpreter stores what
/// the call passes as the line's value (see `interp.Interpreter.capture_func`).
pub fn capture(value: anytype) void {
    // ? An error can't be discarded, and its address can.
    _ = &value;
}

/// The program's debug information, which the root file re-exports where `std.debug.SelfInfo`
/// reads it. The interpreter runs the program, so it alone knows the function and source location
/// each code address belongs to, and the program asks it through `resolveAddress`. Unwinding walks
/// the frame records the interpreter pushes on the program's stack (see `std.debug.StackIterator`).
pub const debug = struct {
    pub const SelfInfo = struct {
        /// The description `getModuleName` returns a module's name from, until its next call, in
        /// memory from `std.debug.getDebugInfoAllocator`, as std's own `SelfInfo` stores its
        /// modules' names.
        module_text: std.ArrayList(u8) = .empty,

        const std = @import("std");

        pub const init: SelfInfo = .{};
        pub const can_unwind = false;

        pub fn deinit(si: *SelfInfo, io: std.Io) void {
            _ = io;
            si.module_text.deinit(std.debug.getDebugInfoAllocator());
        }

        pub fn getSymbols(
            si: *SelfInfo,
            io: std.Io,
            symbol_allocator: std.mem.Allocator,
            text_arena: std.mem.Allocator,
            address: usize,
            include_inline_callers: bool,
            symbols: *std.ArrayList(std.debug.Symbol),
        ) std.debug.SelfInfoError!void {
            _ = si;
            _ = io;

            // ? Frame 0 is the innermost function inlined at the address, and the inline callers
            // follow it out to the function whose code the address is in (see `resolveAddress`).
            const symbols_before = symbols.items.len;
            var frame: usize = 0;
            while (true) : (frame += 1) {
                var location: Location = undefined;
                var text = try text_arena.alloc(u8, 256);
                if (!resolveAddress(address, frame, text.ptr, text.len, &location)) break;
                const text_len = location.name_len + location.module_len + location.file_len;
                if (text_len > text.len) {
                    text = try text_arena.alloc(u8, text_len);
                    if (!resolveAddress(address, frame, text.ptr, text.len, &location)) break;
                }

                const name = text[0..location.name_len];
                const module_name = text[name.len..][0..location.module_len];
                const file_name = text[name.len + module_name.len ..][0..location.file_len];
                try symbols.append(symbol_allocator, .{
                    .name = name,
                    .compile_unit_name = if (module_name.len == 0) null else module_name,
                    .source_location = if (location.line == 0) null else .{
                        .line = location.line,
                        .column = location.column,
                        .file_name = file_name,
                    },
                });
                if (!include_inline_callers) break;
            }
            if (symbols.items.len == symbols_before) return error.MissingDebugInfo;
        }

        pub fn getModuleName(
            si: *SelfInfo,
            io: std.Io,
            address: usize,
        ) std.debug.SelfInfoError![]const u8 {
            _ = io;
            const gpa = std.debug.getDebugInfoAllocator();

            // ? The module is the one of the function whose code the address is in, the last
            // frame; counting the frames doesn't write any text.
            var location: Location = undefined;
            try si.module_text.ensureTotalCapacity(gpa, 256);
            var text = si.module_text.allocatedSlice();
            var frame: usize = 0;
            while (resolveAddress(address, frame + 1, text.ptr, 0, &location)) frame += 1;
            if (!resolveAddress(address, frame, text.ptr, text.len, &location)) {
                return error.MissingDebugInfo;
            }
            const text_len = location.name_len + location.module_len + location.file_len;
            if (text_len > text.len) {
                try si.module_text.ensureTotalCapacity(gpa, text_len);
                text = si.module_text.allocatedSlice();
                if (!resolveAddress(address, frame, text.ptr, text.len, &location)) {
                    return error.MissingDebugInfo;
                }
            }
            if (location.module_len == 0) return error.MissingDebugInfo;
            return text[location.name_len..][0..location.module_len];
        }

        pub fn getModuleSlide(
            si: *SelfInfo,
            io: std.Io,
            address: usize,
        ) std.debug.SelfInfoError!usize {
            _ = si;
            _ = io;
            _ = address;
            return 0;
        }
    };

    /// The interpreter's description of frame `frame` at the code address `address`, frame 0 the
    /// innermost function inlined there (see `interp.debug`).
    extern "interpreter" fn resolveAddress(
        address: usize,
        frame: usize,
        text: [*]u8,
        text_len: usize,
        location: *Location,
    ) bool;

    /// The interpreter's `debug.Location`.
    const Location = extern struct {
        name_len: usize,
        module_len: usize,
        file_len: usize,
        line: u32,
        column: u32,
    };
};
