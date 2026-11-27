//! Validates REPL evaluation against the same expression evaluated by the build's own zig compiler.
//! The REPL renders a value as `@compileLog` prints it. A case's `want` is the rendering `comptimePrint`
//! gives the value the real compiler folds, which is ground truth with no hand-maintained results
//! wherever the two printers agree; where they differ, `rendered` holds the text `@compileLog` prints
//! for the line, read from the build's compiler. The suite is data: a table of source lines and their
//! expected rendering, replayed against a fresh session per case.

const std = @import("std");
const eval = @import("../eval.zig");
const Session = @import("../Session.zig");
const render = @import("../render/Value.zig");
const build_options = @import("build_options");

/// One source program and the rendering its final line must produce. `src` holds the lines in order:
/// every line but the last binds a declaration, and the last is the expression under test.
pub const Case = struct {
    src: []const []const u8,
    /// The oracle rendering, from `want`. A non-reject case sets exactly one of `want` or `rendered`.
    want: ?[]const u8 = null,
    /// A literal expected rendering: the value `@compileLog` prints for the line where it differs from
    /// `want`, or a value zig has no comparable comptime form for (build-specific names).
    rendered: ?[]const u8 = null,
    /// The final line must fail to evaluate instead of producing a value.
    reject: bool = false,
    /// Excluded from the run. The preceding comment gives the reason: a deliberate divergence that zig
    /// itself accepts, or a toolchain defect the pinned compiler carries.
    skip: bool = false,
};

/// The oracle: the rendering the build's own compiler gives `value` when it folds it.
pub fn want(comptime value: anytype) []const u8 {
    return std.fmt.comptimePrint("{any}", .{value});
}

/// Runs every case: a non-reject case must render exactly its expected text; a reject case must fail to
/// evaluate with the compiler's diagnostic. Each failing case is reported before the check fails, so one
/// run shows them all.
pub fn check(gpa: std.mem.Allocator, cases: []const Case) !void {
    var failures: usize = 0;
    for (cases) |case| {
        if (case.skip) continue;
        const line = case.src[case.src.len - 1];

        var diag: std.Io.Writer.Allocating = .init(gpa);
        defer diag.deinit();

        if (case.reject) {
            if (replRun(gpa, case.src, &diag.writer)) |out| {
                gpa.free(out);
                std.debug.print("expected rejection but evaluated: {s}\n", .{line});
                failures += 1;
            } else |err| if (diag.written().len == 0) {
                std.debug.print("failed with {t} but without a diagnostic: {s}\n", .{ err, line });
                failures += 1;
            }
            continue;
        }

        std.debug.assert(case.want != null or case.rendered != null); // ? a non-reject case states its rendering

        const expected = try normalized(gpa, case.want orelse case.rendered.?);
        defer gpa.free(expected);

        const actual_raw = replRun(gpa, case.src, &diag.writer) catch |err| {
            std.debug.print("failed with {t}: {s}\n{s}\n", .{ err, line, diag.written() });
            failures += 1;
            continue;
        };
        defer gpa.free(actual_raw);
        const actual = try normalized(gpa, actual_raw);
        defer gpa.free(actual);

        if (!std.mem.eql(u8, expected, actual)) {
            std.debug.print("mismatch for: {s}\n  expected: {s}\n  found:    {s}\n", .{ line, expected, actual });
            failures += 1;
        }
    }
    if (failures != 0) return error.TestExpectedEqual;
}

/// Pins the REPL's own diagnostic wording for a rejected input (a `.reject` case only checks that it
/// rejects). A rejection writes its message to `diag` while a valid line does not, so the first line
/// that produces diagnostic output is the rejection.
pub fn expectDiagnostic(gpa: std.mem.Allocator, inputs: []const []const u8, needle: []const u8) !void {
    std.debug.assert(inputs.len >= 1); // ? the final input is the one expected to be rejected
    std.debug.assert(needle.len != 0); // ? an empty needle would match any diagnostic

    const session = try Session.init(
        gpa,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();

    var diag: std.Io.Writer.Allocating = .init(gpa);
    defer diag.deinit();

    var rejected = false;
    for (inputs) |source| {
        _ = try eval.report(session, source, &diag.writer);
        if (diag.written().len != 0) {
            rejected = true;
            break;
        }
    }

    try std.testing.expect(rejected);
    if (std.mem.indexOf(u8, diag.written(), needle) == null) {
        std.debug.print("diagnostic did not contain '{s}':\n{s}\n", .{ needle, diag.written() });
        return error.TestDiagnosticMismatch;
    }
}

/// Reconciles the two value printers for comparison: trims surrounding whitespace and drops the `.` the
/// compiler's printer writes before an anonymous aggregate (`.{ ... }`) but the `{any}` oracle omits, so
/// the comparison checks the value, not the bracket style.
fn normalized(gpa: std.mem.Allocator, text: []const u8) ![]u8 {
    const trimmed = std.mem.trim(u8, text, " \r\n\t");
    return std.mem.replaceOwned(u8, gpa, trimmed, ".{", "{");
}

/// Evaluates every line against a fresh session -- earlier lines bind declarations, the last yields the
/// value under test -- and returns its rendering. A rejected final line surfaces as `error.AnalysisFailed`,
/// with the compiler's diagnostic in `diag`.
fn replRun(gpa: std.mem.Allocator, src: []const []const u8, diag: *std.Io.Writer) ![]u8 {
    std.debug.assert(src.len >= 1); // ? src[src.len - 1] below is the line under test; earlier lines bind

    const session = try Session.init(
        gpa,
        build_options.zig_lib,
        build_options.cache_dir,
        "repl_session",
    );
    defer session.deinit();

    for (src[0 .. src.len - 1]) |line| _ = try eval.report(session, line, diag);
    const value = (try eval.report(session, src[src.len - 1], diag)) orelse return error.AnalysisFailed;

    var out: std.Io.Writer.Allocating = .init(gpa);
    defer out.deinit();

    try render.render(value, session.zcu(), &out.writer);
    return gpa.dupe(u8, out.written());
}

test {
    _ = @import("aggregate_test.zig");
    _ = @import("arith_test.zig");
    _ = @import("array_ops_test.zig");
    _ = @import("builtin_test.zig");
    _ = @import("cast_test.zig");
    _ = @import("coercion_test.zig");
    _ = @import("control_flow_test.zig");
    _ = @import("diagnostics_test.zig");
    _ = @import("enum_test.zig");
    _ = @import("error_test.zig");
    _ = @import("fn_test.zig");
    _ = @import("optional_test.zig");
    _ = @import("pointer_test.zig");
    _ = @import("reflect_test.zig");
    _ = @import("runtime_test.zig");
    _ = @import("sad_paths_test.zig");
    _ = @import("slice_test.zig");
    _ = @import("string_render_test.zig");
    _ = @import("struct_test.zig");
    _ = @import("switch_test.zig");
    _ = @import("typeof_test.zig");
    _ = @import("union_test.zig");
    _ = @import("vector_test.zig");
}
