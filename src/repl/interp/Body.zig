//! A captured runtime body: the AIR the interpreter runs, the liveness the backends lower it by
//! (see `Zcu.PerThread.runCodegen`), and the analysis events that tie each instruction to its
//! source (see `Sema.AirOrigin`).

const std = @import("std");
const compiler = @import("compiler");

const Body = @This();

air: compiler.Air,
liveness: compiler.Air.Liveness,
air_origins: []compiler.Sema.AirOrigin,

/// The bodies the interpreter runs, by function.
pub const Map = std.AutoHashMapUnmanaged(compiler.InternPool.Index, Body);

pub fn deinit(body: *Body, gpa: std.mem.Allocator) void {
    body.liveness.deinit(gpa);
    body.air.deinit(gpa);
    gpa.free(body.air_origins);
}
