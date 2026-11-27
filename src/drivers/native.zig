//! The native frontend: the line-driven REPL over the raw-mode terminal.
//! `commands` is its command set in the order `:help` lists them.

const Registry = @import("commands.zig").Registry;
const help = @import("commands.zig").help;
const dump = @import("commands.zig").dump;

pub const Repl = @import("native/Repl.zig");

pub const commands = Registry(&[_]type{
    help,
    dump,
    @import("native/quit.zig"),
    @import("native/theme.zig"),
    @import("native/terminal.zig"),
}, *Repl);

test {
    _ = @import("native/Repl.zig");
    _ = @import("native/quit.zig");
    _ = @import("native/theme.zig");
    _ = @import("native/terminal.zig");
}
