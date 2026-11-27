//! Builds the vendored Zig compiler as an importable module.
//!
//! The compiler source is the `zig` submodule at `src/compiler`, pinned to the
//! same commit as the toolchain that compiles this build. An upgrade is two steps: update
//! the system zig, then pin the submodule to the matching commit. Keeping them equal is why
//! `build_options.version` derives from `builtin.zig_version`, and why the submodule's own
//! `build.zig` configures cleanly as a `b.dependency`.
//!
//! `only_core_functionality` selects the compiler's `core` feature set: every self-hosted backend
//! and linker, with LLVM left out (`have_llvm = false`). One build emits for any target, chosen at
//! runtime, on native and wasm alike. The re-exports the evaluator uses live in `src/compiler.zig`.

const std = @import("std");
const builtin = @import("builtin");

const IoMode = enum { threaded, evented };
const ValueInterpretMode = enum { direct, by_name };

/// The vendored compiler as a module, built for `target`. The importing artifact sets its
/// own `zig_lib_dir` to the dependency's `lib` directory.
pub fn module(
    b: *std.Build,
    target: std.Build.ResolvedTarget,
    optimize: std.builtin.OptimizeMode,
) *std.Build.Module {
    const compiler = b.createModule(.{
        .root_source_file = b.path("src/compiler.zig"),
        .target = target,
        .optimize = optimize,
        .single_threaded = target.result.cpu.arch.isWasm(),
    });
    compiler.addOptions("build_options", buildOptions(b));
    return compiler;
}

fn buildOptions(b: *std.Build) *std.Build.Step.Options {
    // ? `.threaded` derives `InternPool.single_threaded` from the build. On wasm the module is
    // built single threaded, so the InternPool collapses to its single-context path, where
    // `acquire` returns the main id at once. `.evented` forces the concurrent id pool, whose
    // `acquire` blocks.
    const io_mode: IoMode = .threaded;

    const semver = builtin.zig_version;
    const version = b.fmt("{f}", .{semver});
    const version_z = std.fmt.allocPrintSentinel(b.allocator, "{f}", .{semver}, 0) catch @panic("OOM");

    const options = b.addOptions();
    options.addOption(IoMode, "io_mode", io_mode);
    options.addOption(ValueInterpretMode, "value_interpret_mode", .direct);
    options.addOption(bool, "have_llvm", false);
    options.addOption(bool, "llvm_has_m68k", false);
    options.addOption(bool, "llvm_has_csky", false);
    options.addOption(bool, "llvm_has_arc", false);
    options.addOption(bool, "llvm_has_xtensa", false);
    options.addOption(bool, "enable_debug_extensions", false);
    options.addOption(bool, "only_c", false);
    // ? Resolves the compiler's `env` to `core` (see the vendored `src/dev.zig`): all self-hosted
    // backends, no LLVM, without naming one target at build time.
    options.addOption(bool, "only_core_functionality", true);
    options.addOption(bool, "debug_gpa", false);
    options.addOption(bool, "enable_tracy", false);
    options.addOption(bool, "enable_tracy_callstack", false);
    options.addOption(bool, "enable_tracy_allocation", false);
    options.addOption(u32, "tracy_callstack_depth", 0);
    options.addOption(bool, "value_tracing", false);
    options.addOption(bool, "enable_failing_allocator", false);
    options.addOption(u32, "enable_failing_allocator_likelihood", 256);
    options.addOption(u32, "mem_leak_frames", 0);
    options.addOption(std.log.Level, "log_level", .debug);
    options.addOption([:0]const u8, "version", version_z);
    options.addOption([]const u8, "version_string", version);
    options.addOption([]const u8, "minimum_runtime_zig_version_string", version);
    options.addOption(std.SemanticVersion, "semver", semver);
    options.addOption(std.SemanticVersion, "semantic_version", semver);
    return options;
}
