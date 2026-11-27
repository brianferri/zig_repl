const std = @import("std");
const prelude = @import("prelude.zig");

// Stands in for the host intrinsic so the embedded `Io`'s vtable links; this test exercises the
// prelude's construction, not its execution (that runs under the interpreter).
export fn __repl_write_byte(fd: i64, byte: u8) void {
    _ = fd;
    _ = byte;
}

// Compiling this reference materializes the whole `Io` and its vtable, so a break in the prelude's
// source surfaces here as a build failure rather than deep inside a session.
test "the debug-io prelude constructs its io" {
    const io = prelude.std_options_debug_io;
    try std.testing.expect(io.userdata == null);
    try std.testing.expect(@intFromPtr(io.vtable) != 0);
}
