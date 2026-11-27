//! The wasm frontend: its command set and the line input, over the shared core (`repl`).
//! `commands` is ordered as `:help` shows them.

const Registry = @import("commands.zig").Registry;
const help = @import("commands.zig").help;
const dump = @import("commands.zig").dump;
const Session = @import("repl").Session;

pub const LineInput = @import("wasm/LineInput.zig");
pub const themes = @import("editor").themes;

pub const commands = Registry(&[_]type{
    help,
    dump,
    @import("wasm/clear.zig"),
}, *Session);

test {
    _ = LineInput;
}
