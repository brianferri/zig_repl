//! The web explorer's views of a snippet: its syntax tree and ZIR (see `outline`), and each stage a
//! self-hosted backend lowers its functions through (see `lowering`), read through the hooks a
//! compile takes (see `repl.codegen.Hooks`).

pub const outline = @import("explorer/outline.zig");
pub const lowering = @import("explorer/lowering.zig");

test {
    _ = outline;
    _ = lowering;
    _ = @import("explorer/lowering_test.zig");
}
