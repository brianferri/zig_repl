//! Raw-mode terminal input stack: negotiates keyboard protocols, parses the
//! ECMA-48 byte stream, and yields canonical `device.Event`s.

pub const Terminal = @import("terminal/Terminal.zig");

// Exposed for a frontend that supplies its own byte stream.
pub const Parser = @import("terminal/Parser.zig");
pub const Protocol = @import("terminal/Protocol.zig");
pub const Xterm = @import("terminal/protocol/Xterm.zig");

test {
    _ = Terminal;
    _ = @import("terminal/Parser.zig");
    _ = @import("terminal/Protocol.zig");
    _ = @import("terminal/Standard.zig");
    _ = @import("terminal/Negotiate.zig");
    _ = @import("terminal/standard/Csi.zig");
    _ = @import("terminal/standard/Ss2.zig");
    _ = @import("terminal/standard/Ss3.zig");
    _ = @import("terminal/standard/Osc.zig");
    _ = @import("terminal/standard/St.zig");
    _ = @import("terminal/standard/StringCommand.zig");
    _ = @import("terminal/protocol/Xterm.zig");
    _ = @import("terminal/protocol/ModifyOtherKeys.zig");
    _ = @import("terminal/protocol/Kitty.zig");
    _ = @import("terminal/protocol/BracketedPaste.zig");
    _ = @import("terminal/terminal_test.zig");
    // ? Only the host's backend compiles; its OS-specific headers won't cross-build.
    _ = switch (@import("builtin").os.tag) {
        .windows => @import("terminal/platform/Windows.zig"),
        else => @import("terminal/platform/Posix.zig"),
    };
}
