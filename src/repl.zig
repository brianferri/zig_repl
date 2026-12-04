//! Core shared by the REPL frontends. They are separate modules that import this one; it doesn't
//! name a frontend driver, so each frontend links only the surface it needs.

pub const Session = @import("repl/Session.zig");
pub const eval = @import("repl/eval.zig");
pub const explore = @import("repl/explore.zig");
pub const front = @import("repl/front.zig");
/// Compiles a standalone program through the self-hosted backend, so a frontend can run it or
/// record its lowering. The emit target is a runtime argument, so one build serves every target.
pub const codegen = @import("repl/codegen.zig");
/// Records each stage the backend lowers a function through, for the explorer's views.
pub const lowering = @import("repl/lowering.zig");
pub const render = @import("repl/render.zig");

// `zig build test` only discovers tests in files referenced from a module root.
test {
    _ = @import("repl/Session.zig");
    _ = @import("repl/eval.zig");
    _ = @import("repl/explore.zig");
    _ = @import("repl/front.zig");
    _ = @import("repl/render/Value.zig");

    _ = @import("repl/codegen_test.zig");
    _ = @import("repl/lowering_test.zig");
    _ = @import("repl/session_test.zig");
    _ = @import("repl/interp_test.zig");
    _ = @import("repl/interp/os_test.zig");
    _ = @import("repl/compliance.zig");
}
