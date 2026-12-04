//! Interactive line editing over `device.Event`s; depends only on `device`, so any frontend reuses
//! it.

pub const LineEditor = @import("editor/LineEditor.zig");
pub const Theme = @import("editor/Theme.zig");
pub const codepoint_width = @import("editor/codepoint_width.zig");

test {
    _ = LineEditor;
    _ = Theme;
    _ = codepoint_width;
    _ = @import("editor/mock/Device.zig");
}
