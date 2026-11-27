# `div_exact_optimized` -- **Div**ision, **Exact**, **Optimized** float mode

> Same as `div_exact` with optimized float mode.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L161).
The langref calls [`@divExact`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4851)
exact division, and `.optimized` is the float mode [`@setFloatMode`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5503)
selects.

[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14190)
picks it for `@divExact` when the operands are floats, the scope's float mode is `.optimized`,
and runtime safety is off (see
[`airTag`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14535)).
With safety on, Sema emits a `div_trunc` and a remainder check, as for `div_exact`. Integer
operands keep `div_exact` in either float mode.

Compile-time evaluation operates in strict mode (see
[Floating Point Operations](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1123)),
so the difference shows only at runtime.

## Related

- [`div_exact`](div_exact.md) -- `@divExact` in the default `.strict` float mode.
- [`div_trunc_optimized`](div_trunc_optimized.md),
  [`div_floor_optimized`](div_floor_optimized.md),
  [`div_ceil_optimized`](div_ceil_optimized.md) -- the other optimized division.
