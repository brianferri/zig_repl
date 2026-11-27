# `div_floor_optimized` -- **Div**ision, **Floor**ing, **Optimized** float mode

> Same as `div_floor` with optimized float mode.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L145).
The langref calls [`@divFloor`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4864)
floored division, and `.optimized` is the float mode [`@setFloatMode`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5503)
selects.

[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14258)
picks it for `@divFloor` when the operands are floats and the scope's float mode is `.optimized`;
[`airTag`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14535)
makes that choice.
Integer operands keep `div_floor` in either mode.

Compile-time evaluation operates in strict mode (see
[Floating Point Operations](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1123)),
so the difference shows only at runtime.

## Related

- [`div_floor`](div_floor.md) -- `@divFloor` in the default `.strict` float mode.
- [`div_trunc_optimized`](div_trunc_optimized.md), [`div_ceil_optimized`](div_ceil_optimized.md),
  [`div_exact_optimized`](div_exact_optimized.md) -- the other optimized division.
