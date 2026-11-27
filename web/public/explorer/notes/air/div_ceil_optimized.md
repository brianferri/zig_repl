# `div_ceil_optimized` -- **Div**ision, **Ceil**ing, **Optimized** float mode

> Same as `div_ceil` with optimized float mode.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L152).
The langref calls [`@divCeil`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4892)
ceiled division, and `.optimized` is the float mode [`@setFloatMode`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5503)
selects.

[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14326)
picks it for `@divCeil` when the operands are floats and the scope's float mode is `.optimized`;
[`airTag`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14535)
makes that choice.
Integer operands keep `div_ceil` in either mode.

A backend that enables Legalize's
[`expand_div_ceil_optimized`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L190)
receives a `div_float_optimized` followed by `ceil` in its place. The
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L75)
enables it.

Compile-time evaluation operates in strict mode (see
[Floating Point Operations](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1123)),
so the difference shows only at runtime.

## Related

- [`div_ceil`](div_ceil.md) -- `@divCeil` in the default `.strict` float mode.
- [`div_trunc_optimized`](div_trunc_optimized.md),
  [`div_floor_optimized`](div_floor_optimized.md),
  [`div_exact_optimized`](div_exact_optimized.md) -- the other optimized division.
