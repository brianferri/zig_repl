//! Evaluates one REPL input against the session: a declaration binds a name for later lines; an
//! expression yields its folded value. A `decls; trailing expr` input binds the declarations
//! first, so the trailing expression sees them.

const std = @import("std");
const assert = std.debug.assert;

const InputShape = @import("front/InputShape.zig");
const Session = @import("Session.zig");
const compiler = @import("compiler");

const Value = compiler.Value;

/// Evaluates `input` and returns its value, or null for a declaration (which only binds a name).
/// What the line printed while it ran (`std.debug.print`) is written to `diag` first, so it comes
/// before the value the caller renders. Analysis errors, and an input nested deeper than
/// `InputShape.max_nesting_depth`, are rendered to `diag` and reported as null so the prompt keeps
/// going; host errors (OOM, writer) stay fatal.
pub fn report(session: *Session, input: []const u8, diag: *std.Io.Writer) !?Value {
    assert(input.len > 0);
    assert(input.len <= InputShape.max_input_bytes);

    if (try InputShape.exceedsNestingDepth(session.gpa, input)) {
        try diag.print("input nests too deeply (max depth {d})\n", .{InputShape.max_nesting_depth});
        return null;
    }

    const value = reportInput(session, input, diag) catch |err| switch (err) {
        error.AnalysisFailed => null,
        else => {
            session.takeOutput(diag) catch {};
            return err;
        },
    };
    try session.takeOutput(diag);
    return value;
}

fn reportInput(session: *Session, input: []const u8, diag: *std.Io.Writer) !?Value {
    if (try InputShape.splitTrailingExpr(session.gpa, input)) |split| {
        try session.declare(split.decls, diag);
        return try session.evalExpr(split.expr, diag);
    }

    return switch (try InputShape.shapeOf(session.gpa, input)) {
        .declaration => blk: {
            try session.declare(input, diag);
            break :blk null;
        },
        .expression => try session.evalExpr(input, diag),
    };
}
