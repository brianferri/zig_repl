//! Build-time tool: pack a directory into a gzip-compressed tar so `build.zig` can
//! `@embedFile` a standard library without a system `tar`. Entry names are each
//! file's path relative to the source dir, as the module loader's `Buffer.read`
//! expects. Usage: `tar_gz <src_dir> <out.tar.gz> <deps.d>`.
//!
//! The build caches a directory argument by its path, so the tool lists every file it packs in
//! `deps.d`, a Makefile-style dependency file: the build hashes those files' contents, and an
//! edit to any of them packs the archive again.

const std = @import("std");

/// A single source file's ceiling; the standard library's files sit far below it.
const max_file_bytes: std.Io.Limit = .limited(64 * 1024 * 1024);

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const io = init.io;

    var arg_it: std.process.Args.Iterator = .init(init.minimal.args);
    _ = arg_it.skip();
    const src_path = arg_it.next() orelse return error.ExpectedSrcDir;
    const out_path = arg_it.next() orelse return error.ExpectedOutPath;
    const deps_path = arg_it.next() orelse return error.ExpectedDepsPath;

    var src = try std.Io.Dir.openDirAbsolute(io, src_path, .{ .iterate = true });
    defer src.close(io);

    var tar_buf: std.Io.Writer.Allocating = .init(gpa);
    defer tar_buf.deinit();
    var tar_writer: std.tar.Writer = .{ .underlying_writer = &tar_buf.writer };

    var deps: std.Io.Writer.Allocating = .init(gpa);
    defer deps.deinit();
    try writeDepPath(&deps.writer, out_path);
    try deps.writer.writeByte(':');

    var walker = try src.walk(gpa);
    defer walker.deinit(io);
    while (try walker.next(io)) |entry| {
        if (entry.kind != .file) continue;
        const data = try src.readFileAlloc(io, entry.path, gpa, max_file_bytes);
        defer gpa.free(data);
        try tar_writer.writeFileBytes(entry.path, data, .{});

        try deps.writer.writeAll(" \\\n  ");
        const file_path = try std.fs.path.join(gpa, &.{ src_path, entry.path });
        defer gpa.free(file_path);
        try writeDepPath(&deps.writer, file_path);
    }
    try tar_writer.finishPedantically();
    try deps.writer.writeByte('\n');
    try std.Io.Dir.cwd().writeFile(io, .{ .sub_path = deps_path, .data = deps.written() });

    if (std.fs.path.dirname(out_path)) |parent| {
        try std.Io.Dir.cwd().createDirPath(io, parent);
    }
    var out_file = try std.Io.Dir.cwd().createFile(io, out_path, .{});
    defer out_file.close(io);
    var out_buf: [64 * 1024]u8 = undefined;
    var out_writer = out_file.writer(io, &out_buf);

    const window = try gpa.alloc(u8, std.compress.flate.max_window_len);
    defer gpa.free(window);
    var compress = try std.compress.flate.Compress.init(&out_writer.interface, window, .gzip, .default);
    var tar_in: std.Io.Reader = .fixed(tar_buf.written());
    _ = try tar_in.streamRemaining(&compress.writer);
    try compress.finish();
    try out_writer.flush();
}

/// Writes `path` as a Makefile dependency, where a space or `#` needs a backslash.
fn writeDepPath(writer: *std.Io.Writer, path: []const u8) std.Io.Writer.Error!void {
    for (path) |byte| {
        if (byte == ' ' or byte == '#') try writer.writeByte('\\');
        try writer.writeByte(byte);
    }
}
