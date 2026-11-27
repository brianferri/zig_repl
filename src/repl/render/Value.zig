//! Writes a Value to a writer in REPL display form, through the compiler's own value printer.

const std = @import("std");
const compiler = @import("compiler");

const Value = compiler.Value;
const Zcu = compiler.Zcu;

/// Writes a value to `writer` with no trailing newline: callers embed it mid-line. `fmtValue`
/// drives `print_value.format`, the compiler's comptime/error-message value printer.
pub fn render(value: Value, zcu: *Zcu, writer: *std.Io.Writer) std.Io.Writer.Error!void {
    try writer.print("{f}", .{value.fmtValue(zcu)});
}
