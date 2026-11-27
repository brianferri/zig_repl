//! Interactive line editing over `device.Event`s; depends only on `device`, so any frontend reuses
//! it.

pub const LineEditor = @import("editor/LineEditor.zig");
pub const themes = @import("editor/theme.zig");

test {
    _ = LineEditor;
    _ = themes;
    _ = @import("editor/mock/Device.zig");
}
