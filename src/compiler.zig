//! The vendored Zig compiler, re-exported for the evaluator.
//!
//! `compiler` is the pinned `zig` submodule; its compiler sources live under `compiler/src`. They
//! sit under this module's root, so the compiler's own relative imports resolve against the real
//! tree.

pub const Compilation = @import("compiler/src/Compilation.zig");
pub const Module = @import("compiler/src/Module.zig");
pub const Zcu = @import("compiler/src/Zcu.zig");
pub const InternPool = @import("compiler/src/InternPool.zig");
pub const Type = @import("compiler/src/Type.zig");
pub const Value = @import("compiler/src/Value.zig");
pub const Sema = @import("compiler/src/Sema.zig");
pub const comptime_ptr_access = @import("compiler/src/Sema/comptime_ptr_access.zig");
pub const arith = @import("compiler/src/Sema/arith.zig");
pub const Air = @import("compiler/src/Air.zig");
pub const MutableValue = @import("compiler/src/mutable_value.zig").MutableValue;
pub const codegen = @import("compiler/src/codegen.zig");
/// The ZIR text printer `zig ast-check -t` uses, which the explorer prints instructions with.
pub const print_zir = @import("compiler/src/print_zir.zig");

/// The x86_64 backend's MIR, the lowering of each MIR instruction to the machine instructions Emit
/// encodes, and the instruction encoder, which the explorer prints. They carry a backend, so only a
/// codegen build analyzes them.
pub const Mir = @import("compiler/src/codegen/x86_64/Mir.zig");
pub const Lower = @import("compiler/src/codegen/x86_64/Lower.zig");
pub const encoder = @import("compiler/src/codegen/x86_64/encoder.zig");
