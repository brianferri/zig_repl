//! Raw-mode terminal input stack: negotiates keyboard protocols, parses the
//! ECMA-48 byte stream, and yields canonical `device.Event`s.

pub const Terminal = @import("terminal/Terminal.zig");

// Exposed for a frontend that supplies its own byte stream.
pub const Parser = @import("terminal/Parser.zig");
pub const Protocol = @import("terminal/Protocol.zig");
pub const Standard = @import("terminal/Standard.zig");

test {
    _ = Terminal;
    _ = Parser;
    _ = Protocol;
    _ = Standard;
    _ = @import("terminal/Negotiate.zig");
    _ = @import("terminal/terminal_test.zig");
}
