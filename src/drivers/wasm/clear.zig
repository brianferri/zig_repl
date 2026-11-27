//! `:clear` -- wipe the web output log. The log lives in the DOM, which the
//! core cannot reach, so the command calls a host import the page supplies.

const std = @import("std");

const Command = @import("../commands.zig").Command;

/// Provided by the page's import object; clears the scrolling output element.
extern "env" fn replClearOutput() void;

pub fn command(comptime Ctx: type) Command(Ctx) {
    return .{
        .name = "clear",
        .summary = "Clear the output log",
        .run = struct {
            fn run(
                _: Ctx,
                _: []const Command(Ctx),
                _: []const u8,
                _: *std.Io.Writer,
            ) anyerror!void {
                replClearOutput();
            }
        }.run,
    };
}
