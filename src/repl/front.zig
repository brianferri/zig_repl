//! What the REPL reads from an input and its compilation: the input's shape, and the source each
//! ZIR and AIR instruction came from.

pub const InputShape = @import("front/InputShape.zig");
pub const zir_source = @import("front/zir_source.zig");
pub const air_source = @import("front/air_source.zig");

test {
    _ = InputShape;
    _ = zir_source;
    _ = air_source;
}
