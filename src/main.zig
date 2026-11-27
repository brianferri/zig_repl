const std = @import("std");
const repl = @import("repl");
const drivers = @import("drivers");
const build_options = @import("build_options");

/// The compiler logs every scope at debug level in a Debug build, including an InternPool dump after
/// each update; the `zig` binary prints a debug scope only when `--debug-log` names it (see
/// `src/compiler/src/main.zig`), and the REPL hides them all.
pub const std_options: std.Options = .{ .log_level = .info };

pub fn main(init: std.process.Init) !void {
    // * The real compiler resolves `@import("std")` and the project's own imports itself, against
    // the standard library at `zig_lib`. The session grows an incremental source file under
    // `cache_dir`.
    const session = try repl.Session.init(
        init.gpa,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();

    var driver = try drivers.native.Repl.init(session, init.io);
    return driver.run(init.environ_map);
}
