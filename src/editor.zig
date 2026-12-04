//! Interactive line editing over `device.Event`s; depends only on `device`, so any frontend reuses
//! it.

pub const LineEditor = @import("editor/LineEditor.zig");
pub const Theme = @import("editor/Theme.zig");

test {
    _ = LineEditor;
    _ = Theme;
    _ = @import("editor/mock/Device.zig");
}
