# `try_cold` -- **Try**, **Cold**

> Same as `try` except the error branch hint is `.cold`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L529).
The name is [`try`](try.md) plus the branch hint `.cold` of
[`@branchHint`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4609).
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L17849)
picks it when analyzing the error body leaves the branch hint at `.cold`; its comment there names
`errdefer @panic` as one source.

A `try` marks its error branch `.unlikely`; this one marks it `.cold`, which
[`std.lang.BranchHint`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/lang.zig#L1276)
documents as "unlikely to *ever* be reached".

## Related

- [`try`](try.md) -- the same with an `.unlikely` error branch.
- [`try_ptr_cold`](try_ptr_cold.md) -- the cold form through a pointer.
