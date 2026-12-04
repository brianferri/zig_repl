//! Capability negotiation: emits each protocol's `query_sequence` plus a DA1 request as a sync
//! sentinel, then drains every reply in one batched read; the DA1 `c` final byte marks
//! the terminal done talking.

const std = @import("std");
const assert = std.debug.assert;
const Protocol = @import("Protocol.zig");
const Csi = @import("Standard.zig").Csi;

pub const response_buffer_bytes: u32 = 512;

/// The terminal's replies, in `buffer`, which has room for at least `response_buffer_bytes`. A
/// reply that doesn't end in the DA1 sentinel is final once the terminal stays silent: some
/// terminals reply to capability queries and ignore DA1.
pub fn run(
    comptime Backend: type,
    backend: *Backend,
    writer: *std.Io.Writer,
    protocols: []const *Protocol,
    buffer: []u8,
) ![]const u8 {
    assert(buffer.len >= response_buffer_bytes);

    for (protocols) |p| {
        if (p.query_sequence.len == 0) continue;
        try writer.writeAll(p.query_sequence);
    }
    try writer.writeAll("\x1b[c");
    try writer.flush();

    var total: u32 = 0;
    // Probe-phase read returns 0 on timeout; two empty reads (~1s silence) = done.
    var empty_reads: u8 = 0;
    while (total < buffer.len) {
        const n = try backend.read(buffer[total..]);
        if (n == 0) {
            empty_reads += 1;
            if (empty_reads >= 2) break;
            continue;
        }
        total += @intCast(n);
        if (Csi.containsFinal(buffer[0..total], null, 'c')) break;
    }
    return buffer[0..total];
}

test "DA1 termination: ESC[?6c matches" {
    try std.testing.expect(Csi.containsFinal("\x1b[?6c", null, 'c'));
}

test "DA1 termination: ESC[?6;22c matches" {
    try std.testing.expect(Csi.containsFinal("\x1b[?6;22c", null, 'c'));
}

test "DA1 termination: missing 'c' does not match" {
    try std.testing.expect(!Csi.containsFinal("\x1b[?6", null, 'c'));
}

test "DA1 termination: other CSI final byte does not match" {
    try std.testing.expect(!Csi.containsFinal("\x1b[?6u", null, 'c'));
}
