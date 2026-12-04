//! Per-standard escape-sequence parser interface. Each ECMA-48 / VT100 / xterm
//! wire form (CSI, SS3, OSC, ...) lives under `Standard/`; `Parser` dispatches
//! on the byte after ESC. Stateless, so a plain `(introducer, name, parse)` struct.

const std = @import("std");

const Standard = @This();

pub const Csi = @import("Standard/Csi.zig");
pub const Ss2 = @import("Standard/Ss2.zig");
pub const Ss3 = @import("Standard/Ss3.zig");
pub const Osc = @import("Standard/Osc.zig");
pub const St = @import("Standard/St.zig");
pub const StringCommand = @import("Standard/StringCommand.zig");

/// Byte after `ESC` that selects this standard (CSI=`[`, SS3=`O`, OSC=`]`, ...).
introducer: u8,
name: []const u8,
/// Parses from `input[0]` (ESC) to the end of the wire form; yields a `null`
/// token with `consumed=0` when the input is incomplete.
parse: *const fn (input: []const u8) Result,

pub const Result = struct {
    token: ?Token,
    consumed: u32,
};

/// Scans a string-command payload (`ESC <id> <payload> ST`) from `input[2]` for
/// its terminator -- BEL (0x07) or ST (`ESC \`) -- returning the payload end and
/// the bytes consumed through the terminator, or null when none is present yet.
pub fn scanStringTerminated(input: []const u8) ?struct { payload_end: u32, consumed: u32 } {
    var i: u32 = 2;
    while (i < input.len) : (i += 1) {
        if (input[i] == 0x07) return .{ .payload_end = i, .consumed = i + 1 };
        if (input[i] == 0x1b and i + 1 < input.len and input[i + 1] == '\\') {
            return .{ .payload_end = i, .consumed = i + 2 };
        }
    }
    return null;
}

/// Classified escape sequence emitted by `Parser`; each protocol decides how to
/// interpret it into a high-level `Event`.
pub const Token = union(enum) {
    /// The codepoint of a character other than ESC: a printable or C0 control passed through
    /// unchanged so protocols decide whether e.g. 0x03 is "Ctrl+C" or "ETX byte", or a decoded
    /// UTF-8 sequence, U+FFFD when it is malformed.
    ground: u21,
    /// `ESC` then a printable character, which a terminal sends for Alt with that character: its
    /// codepoint, decoded when it is a UTF-8 sequence.
    escape_alt: u21,
    csi: Csi.Sequence,
    ss3: Ss3.Sequence,
    /// `ESC ] ... ST` payload, verbatim.
    osc: []const u8,
    /// Lone ESC press: another byte didn't follow it within the parser's window.
    bare_escape,
};

test {
    _ = Csi;
    _ = Ss2;
    _ = Ss3;
    _ = Osc;
    _ = St;
    _ = StringCommand;
}
