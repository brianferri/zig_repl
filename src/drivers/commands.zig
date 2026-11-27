//! The command framework (`:name` dispatch) and the commands every frontend shares. Each frontend
//! builds its own set with `Registry`, adding the commands only it has.

pub const Command = @import("commands/Command.zig").Command;
pub const Registry = @import("commands/registry.zig").Registry;
pub const help = @import("commands/help.zig");
pub const dump = @import("commands/dump.zig");
