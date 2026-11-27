//! The REPL's frontends over the shared core (`repl`). A build references only the frontend its
//! entry point runs, so the other one is never analyzed for that target.

pub const native = @import("drivers/native.zig");
pub const wasm = @import("drivers/wasm.zig");

test {
    _ = @import("drivers/commands/Command.zig");
    _ = @import("drivers/commands/registry.zig");
    _ = @import("drivers/commands/help.zig");
    _ = @import("drivers/commands/dump.zig");
    _ = native;
    _ = wasm;
}
