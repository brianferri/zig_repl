//! Terminal subsystem entry point: owns the platform backend, capability negotiation, the parser,
//! and the active Protocols. Consumers call `readEvent` for one canonical `Event`; no
//! escape-sequence or OS detail should leak past this boundary.

const std = @import("std");
const assert = std.debug.assert;
const builtin = @import("builtin");

const Event = @import("device").Event;
const Negotiate = @import("Negotiate.zig");
const Parser = @import("Parser.zig");
const Protocol = @import("Protocol.zig");
const Device = @import("device").Device;
const Color = @import("device").Color;

const Kitty = Protocol.Kitty;
const ModifyOtherKeys = Protocol.ModifyOtherKeys;
const Xterm = Protocol.Xterm;
const BracketedPaste = Protocol.BracketedPaste;

/// Comptime-selected backend module; backends share one public surface.
pub const PlatformBackend = switch (builtin.os.tag) {
    .windows => @import("Terminal/Windows.zig"),
    else => @import("Terminal/Posix.zig"),
};

const Terminal = @This();

/// 256 fits the worst-case CSI report (e.g. `CSI 13:1:1;1:2;65u`) plus slack.
const read_buffer_bytes: u32 = 256;

backend: PlatformBackend,
writer: *std.Io.Writer,
gpa: std.mem.Allocator,
/// Highest-priority first.
protocols: []const *Protocol,
/// Allocated, so the pointer to it in `protocols` stays valid when the `Terminal` moves.
bracketed_paste: *BracketedPaste,
/// Embedded by value so `device()` can hand out `&interface`.
interface: Device,
read_buffer: [read_buffer_bytes]u8 = @splat(0),
read_buffer_len: u32 = 0,

/// `input_bytes_max` is the longest line the consumer of the events takes, which bounds a paste
/// (see `BracketedPaste.init`).
pub fn init(
    gpa: std.mem.Allocator,
    io: std.Io,
    writer: *std.Io.Writer,
    environ: *const std.process.Environ.Map,
    input_bytes_max: u32,
) !Terminal {
    const bracketed_paste = try gpa.create(BracketedPaste);
    errdefer gpa.destroy(bracketed_paste);
    bracketed_paste.* = try .init(gpa, input_bytes_max);
    errdefer bracketed_paste.deinit(gpa);

    // ? Priority order: the paste protocol claims a paste's start marker before any keypress
    // interpreter sees it.
    const known_protocols = [_]*Protocol{
        bracketed_paste.protocol(),
        Kitty.protocol(),
        ModifyOtherKeys.protocol(),
        Xterm.protocol(),
    };

    var backend = try PlatformBackend.init(gpa, io);
    errdefer backend.deinit(gpa);

    try backend.setRawMode(.probe);
    var probe_buffer: [Negotiate.response_buffer_bytes]u8 = undefined;
    const negotiation = try Negotiate.run(
        PlatformBackend,
        &backend,
        writer,
        &known_protocols,
        &probe_buffer,
    );
    try backend.setRawMode(.interactive);

    const protocols = try buildActive(gpa, &known_protocols, negotiation);
    errdefer gpa.free(protocols);

    for (protocols) |p| {
        if (p.setup_sequence.len == 0) continue;
        try writer.writeAll(p.setup_sequence);
    }
    try writer.flush();

    return .{
        .backend = backend,
        .writer = writer,
        .gpa = gpa,
        .protocols = protocols,
        .bracketed_paste = bracketed_paste,
        .interface = .{
            .color_level = Color.fromEnv(environ),
            .vtable = &device_vtable,
        },
    };
}

/// Valid only for a `Terminal` at a stable address: the vtable resolves
/// `*Terminal` from `&interface` via `@fieldParentPtr`, so a copy's `&interface`
/// points back at the wrong object.
pub fn device(term: *Terminal) *Device {
    return &term.interface;
}

const device_vtable: Device.VTable = .{ .readEvent = vtableReadEvent };

fn vtableReadEvent(d: *Device) anyerror!?Event.Event {
    const term: *Terminal = @fieldParentPtr("interface", d);
    return term.readEvent();
}

pub fn deinit(term: *Terminal) void {

    // ? Reverse priority: a protocol's teardown must undo its setup before the
    // lower-priority protocols' run.
    var i: u32 = @intCast(term.protocols.len);
    while (i > 0) {
        i -= 1;
        const p = term.protocols[i];
        if (p.teardown_sequence.len == 0) continue;
        // ? There isn't a caller to propagate to, and a panic would strand the terminal in
        // raw mode; swallow so the remaining tear-downs still run.
        term.writer.writeAll(p.teardown_sequence) catch {};
    }
    term.writer.flush() catch {};

    term.gpa.free(term.protocols);
    term.bracketed_paste.deinit(term.gpa);
    term.gpa.destroy(term.bracketed_paste);
    term.backend.deinit(term.gpa);
    term.* = undefined;
}

/// Returns `null` on stdin EOF; blocks until an event is available.
pub fn readEvent(term: *Terminal) !?Event.Event {
    while (true) {
        if (term.parsePending()) |event| return event;
        // ? What's left is one incomplete sequence; one longer than the buffer is dropped.
        if (term.read_buffer_len >= read_buffer_bytes) {
            term.read_buffer_len = 0;
            continue;
        }
        const n = try term.backend.read(term.read_buffer[term.read_buffer_len..]);
        if (n == 0) return null;
        term.read_buffer_len += @intCast(n);
    }
}

/// The next event the buffered bytes make, or null when they end in an incomplete sequence (or
/// are used up) and the caller reads more.
fn parsePending(term: *Terminal) ?Event.Event {
    // ? Each pass consumes >0 bytes from a finite buffer, so the loop is bounded.
    while (term.read_buffer_len > 0) {
        const pending = term.read_buffer[0..term.read_buffer_len];
        const next = interpretNext(term.protocols, term.bracketed_paste, pending);
        if (next.consumed == 0) return null;
        @memmove(
            term.read_buffer[0 .. term.read_buffer_len - next.consumed],
            term.read_buffer[next.consumed..term.read_buffer_len],
        );
        term.read_buffer_len -= next.consumed;
        if (next.event) |event| return event;
    }
    return null;
}

/// One step of input from the front of `pending`: the bytes it takes and the event they make, if
/// any. An open paste takes its bytes as they are; otherwise the parser frames a token for
/// `protocols` to interpret. Zero bytes taken means `pending` ends in an incomplete sequence.
pub fn interpretNext(
    protocols: []const *Protocol,
    bracketed_paste: *BracketedPaste,
    pending: []const u8,
) struct { consumed: u32, event: ?Event.Event } {
    assert(pending.len > 0);
    if (bracketed_paste.in_paste) {
        const taken = bracketed_paste.takePasted(pending);
        return .{ .consumed = taken.consumed, .event = taken.event };
    }
    const result = Parser.parse(pending);
    // ? A dropped sequence, such as a DCS reply, consumes bytes and doesn't yield a token.
    const token = result.token orelse return .{ .consumed = result.consumed, .event = null };
    return .{ .consumed = result.consumed, .event = Protocol.interpret(protocols, token) };
}

/// Each known protocol's `detectSupport` decides inclusion; `known`'s order
/// (priority) is preserved.
fn buildActive(
    gpa: std.mem.Allocator,
    known: []const *Protocol,
    response: []const u8,
) ![]const *Protocol {
    assert(known.len > 0);
    var list: std.ArrayList(*Protocol) = .empty;
    errdefer list.deinit(gpa);
    for (known) |p| {
        if (Protocol.detectSupport(p, response)) try list.append(gpa, p);
    }
    assert(list.items.len <= known.len);
    return list.toOwnedSlice(gpa);
}

test {
    // ? Only the host's backend compiles; its OS-specific headers won't cross-build.
    _ = PlatformBackend;
}
