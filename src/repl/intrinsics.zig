//! The REPL's I/O seam over the real compiler. The interpreter routes a call to an `extern`
//! intrinsic into `handleExtern`, which services it against host state: `__repl_write_byte` appends
//! to the session's sink, the output the REPL reads back for the line. The page intrinsics map and
//! unmap blocks of the interpreter's memory, so the interpreter services them itself.
//!
//! `prelude` declares the intrinsic and binds `std.Options.debug_io` to an `Io` whose stderr writes
//! funnel through it. The compiler rejects an `extern` call at comptime, so a line that reaches the
//! intrinsic runs on the runtime plane (see `Session.evalExpr`).

const std = @import("std");
const compiler = @import("compiler");

/// Where a running line's output accumulates. The session points this at its sink before each eval.
pub var sink: ?*std.Io.Writer = null;

/// The write intrinsic's ABI symbol, from the prelude that declares it: the one place the name lives.
pub const write_byte_symbol = @import("prelude.zig").write_byte_symbol;

/// `write_byte_symbol` interned in the session's pool, so dispatch is an integer handle compare
/// instead of a byte walk. Set at session standup, once the intern pool exists.
pub var write_byte_name: compiler.InternPool.OptionalNullTerminatedString = .none;

/// The page intrinsics' ABI symbols, from the prelude that declares them. The interpreter services
/// them against its memory (see `interp.Interpreter.pageMap`).
pub const page_map_symbol = @import("prelude.zig").page_map_symbol;
pub const page_unmap_symbol = @import("prelude.zig").page_unmap_symbol;

/// The page intrinsics' names interned in the session's pool, as `write_byte_name` is.
pub var page_map_name: compiler.InternPool.OptionalNullTerminatedString = .none;
pub var page_unmap_name: compiler.InternPool.OptionalNullTerminatedString = .none;

/// Services a call to an `extern` intrinsic against host state for the runtime interpreter. Returns
/// the call's value, or `null` when the name is not a REPL intrinsic.
pub fn handleExtern(
    pt: compiler.Zcu.PerThread,
    ext: compiler.InternPool.Key.Extern,
    args: []const compiler.Value,
) compiler.Zcu.CompileError!?compiler.Value {
    const name = pt.zcu.intern_pool.getNav(ext.owner_nav).name;
    if (name.toOptional() == write_byte_name) {
        if (sink) |out| {
            const byte: u8 = @intCast(args[1].toUnsignedInt(pt.zcu));
            out.writeByte(byte) catch {};
        }
        return compiler.Value.fromInterned(.void_value);
    }
    return null;
}

/// The prelude's file name in the session's source directory, beside the session source.
pub const prelude_path = "prelude.zig";

/// Declares the write intrinsic and an `Io` that routes stderr writes through it (see `prelude.zig`).
/// It is its own file, so its declarations stay out of the namespace the session's lines share.
pub const prelude = @embedFile("prelude.zig");

/// Opens the session source: the root file re-exports the prelude's `Io`, where `std.Options.debug_io`
/// reads it (see `std.Options`), its panic handler, where `std.lang.panic` reads it, its page
/// allocator, where `std.heap.page_allocator` reads it, and the write intrinsic, so a line can call
/// it directly.
pub const root_header =
    "pub const std_options_debug_io = @import(\"" ++ prelude_path ++ "\").std_options_debug_io;\n" ++
    "pub const panic = @import(\"" ++ prelude_path ++ "\").panic;\n" ++
    "pub const os = @import(\"" ++ prelude_path ++ "\").os;\n" ++
    "pub const " ++ write_byte_symbol ++ " = @import(\"" ++ prelude_path ++ "\")." ++ write_byte_symbol ++ ";\n";
