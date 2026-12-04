//! What the REPL reads from an input and its compilation: the input's shape, the source each ZIR
//! and AIR instruction came from, and the bodies each AIR instruction nests.

pub const InputShape = @import("front/InputShape.zig");
pub const zir_source = @import("front/zir_source.zig");
pub const air_source = @import("front/air_source.zig");
pub const air_bodies = @import("front/air_bodies.zig");

test {
    _ = InputShape;
    _ = zir_source;
    _ = air_source;
    _ = air_bodies;
}
