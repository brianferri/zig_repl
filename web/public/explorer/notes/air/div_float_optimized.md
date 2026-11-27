# `div_float_optimized` -- **Div**ision, **Float**, **Optimized** float mode

> Same as `div_float` with optimized float mode.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L131).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `/` Division, and `.optimized` is the float mode [`@setFloatMode`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5503)
selects.

[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14088)
picks it for `/` on floats when the scope's float mode is `.optimized`. In that mode a float
division by zero is illegal behavior (see [Division by Zero](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L6340)),
and with runtime safety on, Sema adds a check that the divisor isn't zero before the division.

Compile-time evaluation operates in strict mode (see
[Floating Point Operations](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1123)),
so the difference shows only at runtime.

## Related

- [`div_float`](div_float.md) -- `/` on floats in the default `.strict` float mode.
- [`div_trunc_optimized`](div_trunc_optimized.md), [`rem_optimized`](rem_optimized.md) -- other
  optimized float division.
