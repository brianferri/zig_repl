//! A prompt theme, and the registry of the themes under `Theme/`. A `Theme` is a *preference*; the
//! terminal's `Color.ColorLevel` (a capability) decides how much color renders.
//!
//! `Prompt` stores its visible `width` apart from its emitted bytes: cursor positioning counts
//! `width`, and the zero-width SGR escapes take up no columns, so a colored prompt leaves the
//! cursor in sync.

const std = @import("std");
const assert = std.debug.assert;

const ColorLevel = @import("device").Color.ColorLevel;

const Theme = @This();

name: []const u8,
primary: Prompt,
continuation: Prompt,
palette: Palette,

const Style = std.Io.Terminal.Style;

/// SGR reset of the foreground only.
const reset = std.fmt.comptimePrint("\x1b[{d}m", .{@backingInt(Style.Color.default)});

/// A 24-bit color for a non-terminal frontend; the terminal renders via `Color`'s SGR sequences.
pub const Rgb = struct { r: u8, g: u8, b: u8 };

/// The scheme's surface colors for a graphical frontend; the terminal draws only
/// the prompt. Role names follow the Catppuccin convention, darkest to lightest.
pub const Palette = struct {
    base: Rgb,
    mantle: Rgb,
    crust: Rgb,
    surface0: Rgb,
    surface1: Rgb,
    text: Rgb,
    subtext: Rgb,
    overlay: Rgb,
};

/// A foreground color: RGB plus one SGR sequence per capability tier.
pub const Color = struct {
    rgb: Rgb,
    truecolor: []const u8,
    palette256: []const u8,
    basic: []const u8,

    /// The color `rgb`, shown as the xterm 256-color palette entry `palette_index` and as `basic`
    /// where the terminal supports fewer colors.
    pub fn init(comptime rgb: Rgb, comptime palette_index: u8, comptime basic: Style.Color) Color {
        return .{
            .rgb = rgb,
            .truecolor = std.fmt.comptimePrint("\x1b[38;2;{d};{d};{d}m", .{ rgb.r, rgb.g, rgb.b }),
            .palette256 = std.fmt.comptimePrint("\x1b[38;5;{d}m", .{palette_index}),
            .basic = std.fmt.comptimePrint("\x1b[{d}m", .{@backingInt(basic)}),
        };
    }

    /// The SGR sequence for `level`, or "" when uncolored. A colored level
    /// must resolve non-empty: a blank tier is a construction bug, not "no color".
    pub fn escape(color: Color, level: ColorLevel) []const u8 {
        const sequence = switch (level) {
            .none => "",
            .basic => color.basic,
            .palette256 => color.palette256,
            .truecolor => color.truecolor,
        };
        if (level != .none) assert(sequence.len != 0);
        return sequence;
    }

    /// Write `text` wrapped in this color at `level`. At `.none` this is
    /// exactly `text`, so piped output doesn't contain escapes.
    pub fn write(color: Color, writer: *std.Io.Writer, text: []const u8, level: ColorLevel) !void {
        assert(@intFromPtr(writer) != 0);
        const sequence = color.escape(level);
        if (sequence.len != 0) try writer.writeAll(sequence);
        try writer.writeAll(text);
        if (sequence.len != 0) try writer.writeAll(reset);
    }
};

pub const Prompt = struct {
    text: []const u8,
    color: Color,

    /// The editor counts one byte as one column (no wide-character
    /// handling), so prompt text must be single-width.
    pub fn width(prompt: Prompt) usize {
        assert(prompt.text.len != 0);
        return prompt.text.len;
    }

    /// Emit the prompt's text in its color at `level`.
    pub fn write(prompt: Prompt, writer: *std.Io.Writer, level: ColorLevel) !void {
        assert(prompt.text.len != 0);
        try prompt.color.write(writer, prompt.text, level);
    }
};

/// Every theme a frontend offers, each in its own file under `Theme/`.
pub const registered = [_]*const Theme{
    &@import("Theme/zig.zig").theme,
    &@import("Theme/adwaita_dark.zig").theme,
    &@import("Theme/catppuccin.zig").theme,
};

pub const default = registered[0];

/// Writes every registered theme name, colored and comma-separated. The caller supplies any
/// surrounding label and newline.
pub fn writeList(w: *std.Io.Writer, level: ColorLevel) !void {
    for (registered, 0..) |theme, index| {
        if (index != 0) try w.writeAll(", ");
        try theme.primary.color.write(w, theme.name, level);
    }
}

/// Writes the registered themes as a JSON array of `{ name, accent, palette }`, so a graphical
/// frontend paints its surfaces and prompt from the same registry the terminal draws from.
pub fn writeJson(w: *std.Io.Writer) std.Io.Writer.Error!void {
    const Entry = struct { name: []const u8, accent: Rgb, palette: Palette };
    var entries: [registered.len]Entry = undefined;
    for (registered, &entries) |theme, *entry| {
        entry.* = .{
            .name = theme.name,
            .accent = theme.primary.color.rgb,
            .palette = theme.palette,
        };
    }
    try std.json.Stringify.value(entries[0..], .{}, w);
}

/// The registered theme named `name`, or null when none has that name.
pub fn byName(name: []const u8) ?*const Theme {
    assert(name.len != 0);
    for (registered) |theme| {
        if (std.mem.eql(u8, theme.name, name)) return theme;
    }
    return null;
}

const testing = std.testing;

test "byName resolves every registered theme and rejects an unknown one" {
    for (registered) |theme| {
        try testing.expectEqual(theme, byName(theme.name).?);
    }
    try testing.expectEqual(@as(?*const Theme, null), byName("nope"));
}

test "writeJson lists every registered theme with its accent and palette" {
    var sink: std.Io.Writer.Allocating = .init(testing.allocator);
    defer sink.deinit();
    try writeJson(&sink.writer);

    const Entry = struct { name: []const u8, accent: Rgb, palette: Palette };
    const json = sink.writer.buffered();
    const parsed = try std.json.parseFromSlice([]Entry, testing.allocator, json, .{});
    defer parsed.deinit();
    try testing.expectEqual(registered.len, parsed.value.len);
    for (registered, parsed.value) |theme, entry| {
        try testing.expectEqualStrings(theme.name, entry.name);
        try testing.expectEqual(theme.primary.color.rgb, entry.accent);
        try testing.expectEqual(theme.palette, entry.palette);
    }
}

const test_color: Color = .init(.{ .r = 1, .g = 2, .b = 3 }, 9, .yellow);

test "Prompt.width counts visible columns, not color bytes" {
    const prompt: Prompt = .{ .text = ">>> ", .color = test_color };
    try testing.expectEqual(@as(usize, 4), prompt.width());
}

test "Prompt.write emits bare text at none, wraps with the tier's SGR otherwise" {
    var sink: std.Io.Writer.Allocating = .init(testing.allocator);
    defer sink.deinit();
    const prompt: Prompt = .{ .text = ">>> ", .color = test_color };

    try prompt.write(&sink.writer, .none);
    try testing.expectEqualStrings(">>> ", sink.writer.buffered());

    sink.clearRetainingCapacity();
    try prompt.write(&sink.writer, .truecolor);
    try testing.expectEqualStrings("\x1b[38;2;1;2;3m>>> \x1b[39m", sink.writer.buffered());

    sink.clearRetainingCapacity();
    try prompt.write(&sink.writer, .palette256);
    try testing.expectEqualStrings("\x1b[38;5;9m>>> \x1b[39m", sink.writer.buffered());

    sink.clearRetainingCapacity();
    try prompt.write(&sink.writer, .basic);
    try testing.expectEqualStrings("\x1b[33m>>> \x1b[39m", sink.writer.buffered());
}
