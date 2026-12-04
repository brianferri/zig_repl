//! Input-device abstraction: a frontend's input source implements `Device` (the interface the
//! shared `LineEditor` drives), producing canonical `Event`s and reporting a `Color` capability.
//! The posix tty stack (`terminal/`) implements it.

pub const Device = @import("device/Device.zig");
pub const Event = @import("device/Event.zig");
pub const Color = @import("device/Color.zig");

test {
    _ = Device;
    _ = Event;
    _ = Color;
}
