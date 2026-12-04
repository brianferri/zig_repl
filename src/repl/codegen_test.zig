const std = @import("std");
const codegen = @import("codegen.zig");
const Environment = @import("env.zig").Environment;
const build_options = @import("build_options");

test "compiles a printing program (compiler_rt linked) to a wasm binary" {
    const gpa = std.heap.smp_allocator;
    var env = Environment.init(gpa);
    defer env.deinit();
    const io = env.io();

    const out_path = ".zig-cache/codegen_out.wasm";

    var diag_buf: [8192]u8 = undefined;
    var diag = std.Io.Writer.fixed(&diag_buf);
    codegen.compile(
        gpa,
        &env,
        build_options.zig_lib,
        build_options.cache_dir,
        .{ .cpu_arch = .wasm32, .os_tag = .wasi },
        .Exe,
        \\const std = @import("std");
        \\pub fn main() void {
        \\    std.debug.print("hi from codegen\n", .{});
        \\}
    ,
        out_path,
        &diag,
        .{},
    ) catch |err| {
        std.debug.print("codegen failed: {s}\n{s}\n", .{ @errorName(err), diag.buffered() });
        return err;
    };

    const bytes = try std.Io.Dir.cwd().readFileAlloc(io, out_path, gpa, .limited(64 * 1024 * 1024));
    defer gpa.free(bytes);
    try std.testing.expect(bytes.len > 8);
    try std.testing.expectEqualSlices(u8, "\x00asm", bytes[0..4]);
}
