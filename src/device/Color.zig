//! Terminal color capability, resolved at init via `fromEnv`; `detect` takes
//! the environment strings as arguments.

const std = @import("std");

/// Widest to narrowest. A non-terminal context never constructs a `Terminal`,
/// so it stays at `.none` and emits no escapes.
pub const ColorLevel = enum { none, basic, palette256, truecolor };

/// Precedence: `no_color`, then `COLORTERM`, then `TERM`.
pub fn detect(no_color: bool, colorterm: ?[]const u8, term: ?[]const u8) ColorLevel {
    if (no_color) return .none;
    if (colorterm) |c| {
        if (std.mem.eql(u8, c, "truecolor") or std.mem.eql(u8, c, "24bit")) {
            return .truecolor;
        }
    }
    if (term) |t| {
        if (std.mem.indexOf(u8, t, "256color") != null) return .palette256;
    }
    return .basic;
}

/// The level the environment asks for: `NO_COLOR` disables color as the compiler reads it (see
/// `std.zig.Color.settingFromEnvironment`), and otherwise `COLORTERM` and `TERM` pick the tier. A
/// `Terminal` always writes to a terminal, so `CLICOLOR_FORCE` and the default agree.
pub fn fromEnv(environ: *const std.process.Environ.Map) ColorLevel {
    const no_color = std.zig.Color.settingFromEnvironment(environ) == .off;
    return detect(no_color, environ.get("COLORTERM"), environ.get("TERM"));
}

const testing = std.testing;

test "detect: NO_COLOR forces none over any tier" {
    try testing.expectEqual(ColorLevel.none, detect(true, "truecolor", "xterm-256color"));
}

test "detect: tiers from COLORTERM then TERM" {
    try testing.expectEqual(ColorLevel.truecolor, detect(false, "truecolor", "xterm"));
    try testing.expectEqual(ColorLevel.truecolor, detect(false, "24bit", null));
    try testing.expectEqual(ColorLevel.palette256, detect(false, null, "xterm-256color"));
    try testing.expectEqual(ColorLevel.basic, detect(false, null, "xterm"));
    try testing.expectEqual(ColorLevel.basic, detect(false, null, null));
}
