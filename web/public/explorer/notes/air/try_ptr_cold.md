# `try_ptr_cold` -- **Try** through a **P**oin**t**e**r**, **Cold**

> Same as `try_ptr` except the error branch hint is `.cold`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L538).
The name is [`try_ptr`](try_ptr.md) plus the branch hint `.cold` of
[`@branchHint`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4609).
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L17923)
picks it when analyzing the error body leaves the branch hint at `.cold`, as an `errdefer` that
calls `@panic` does.

## Related

- [`try_ptr`](try_ptr.md) -- the same with an `.unlikely` error branch.
- [`try_cold`](try_cold.md) -- the cold form on an error union value.
