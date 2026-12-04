//! The source each AIR instruction came from, read from the analysis events Sema records beside the
//! AIR (see `Sema.AirOrigin`): the innermost ZIR instruction with a position, and that
//! instruction's span (see `zir_source`).

const std = @import("std");
const compiler = @import("compiler");
const zir_source = @import("zir_source.zig");

const Air = compiler.Air;
const InternPool = compiler.InternPool;
const Sema = compiler.Sema;
const Zcu = compiler.Zcu;

const Allocator = std.mem.Allocator;
const assert = std.debug.assert;

/// A byte range of a source file.
pub const Span = struct {
    lo: u32,
    hi: u32,
};

/// An instruction's source: the file it lies in, its span there, and the ZIR instruction it came
/// from.
pub const Source = struct {
    file: Zcu.File.Index,
    span: Span,
    zir: u32,
};

/// The nested bodies an origin is followed through; bodies nested deeper share the deepest one's
/// origin.
pub const frames_max = 256;

/// The source of each instruction analysis appended, from `air_origins`. An instruction takes the
/// innermost ZIR instruction with a position in `file`, or in any file when `file` is null. One
/// from another file, such as an inlined call into std, or one that lacks a position takes the
/// instruction its body belongs to. An `arg` names its parameter directly.
pub fn airSources(
    arena: Allocator,
    zcu: *Zcu,
    file: ?Zcu.File.Index,
    func_index: InternPool.Index,
    air: Air,
    air_origins: []const Sema.AirOrigin,
) Allocator.Error![]?Source {
    const sources = try arena.alloc(?Source, air.instructions.len);
    @memset(sources, null);

    var frames: [frames_max]?Source = undefined;
    var frames_len: u32 = 0;
    var frames_untracked: u32 = 0;
    for (air_origins, 0..) |origin, origin_index| {
        switch (origin.event) {
            .enter => if (frames_len == frames_max) {
                frames_untracked += 1;
            } else {
                frames[frames_len] = null;
                frames_len += 1;
            },
            .inst => |at| if (frames_untracked == 0) {
                assert(frames_len > 0);
                frames[frames_len - 1] = try zirSource(zcu, file, at.baseline, at.inst);
            },
            .leave => if (frames_untracked > 0) {
                frames_untracked -= 1;
            } else {
                assert(frames_len > 0);
                frames_len -= 1;
            },
        }
        const end = if (origin_index + 1 < air_origins.len)
            air_origins[origin_index + 1].air_len
        else
            air.instructions.len;
        const source = innermost(frames[0..frames_len]);
        for (sources[origin.air_len..end]) |*slot| slot.* = source;
    }

    const tags = air.instructions.items(.tag);
    const datas = air.instructions.items(.data);
    for (tags, datas, sources) |tag, data, *slot| {
        if (tag != .arg) continue;
        slot.* = try paramSource(zcu, file, func_index, data.arg.zir_param_index);
    }
    return sources;
}

fn innermost(frames: []const ?Source) ?Source {
    var index = frames.len;
    while (index > 0) {
        index -= 1;
        if (frames[index]) |source| return source;
    }
    return null;
}

/// The source of instruction `inst`, whose offsets are relative to `baseline`, when it has a
/// position, in `file` when that isn't null.
fn zirSource(
    zcu: *Zcu,
    file: ?Zcu.File.Index,
    baseline: Zcu.LazySrcLoc.Baseline,
    inst: std.zig.Zir.Inst.Index,
) Allocator.Error!?Source {
    const file_index, const base = baseline.resolve(zcu) orelse return null;
    if (file) |only| if (file_index != only) return null;
    const source_file = zcu.fileByIndex(file_index);
    // ? A file that can't be read leaves the instruction's position unknown, as std prints a frame
    // whose source it can't read.
    const tree = source_file.getTree(zcu) catch |err| switch (err) {
        error.OutOfMemory => |oom| return oom,
        else => return null,
    };
    const zir = source_file.zir.?;
    const span = zir_source.span(zir, tree, base, inst) orelse return null;
    return .{
        .file = file_index,
        .span = .{ .lo = span.start, .hi = span.end },
        .zir = @backingInt(inst),
    };
}

/// The source of parameter `param_index` of `func_index`, the `param` instruction of its
/// declaration (see `Zir.getFnInfo`), in `file` when that isn't null.
fn paramSource(
    zcu: *Zcu,
    file: ?Zcu.File.Index,
    func_index: InternPool.Index,
    param_index: u32,
) Allocator.Error!?Source {
    const ip = &zcu.intern_pool;
    const func = zcu.funcInfo(func_index);
    const body = func.zirBodyInstUnordered(ip).resolveFull(ip) orelse return null;
    if (file) |only| if (body.file != only) return null;
    const zir = zcu.fileByIndex(body.file).zir.?;
    const fn_info = zir.getFnInfo(body.inst);
    // ? Analysis numbers an `arg` by its parameter's place in the parameter body (see
    // `Zcu.PerThread.analyzeFuncBodyInner`).
    assert(param_index < fn_info.param_body.len);
    const nav = ip.getNav(func.owner_nav);
    const baseline: Zcu.LazySrcLoc.Baseline = .{ .inst = nav.analysis.?.zir_index, .node = .main };
    return zirSource(zcu, file, baseline, fn_info.param_body[param_index]);
}
