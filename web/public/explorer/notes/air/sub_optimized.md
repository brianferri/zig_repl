# `sub_optimized` -- **Sub**traction, **Optimized** float mode

> Float subtraction. The instruction is allowed to have equal or more mathematical accuracy than
> strict IEEE-757 float subtraction. If either operand is NaN, the result value is undefined. Uses
> the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L87).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `-` Subtraction, and `.optimized` is the float mode [`@setFloatMode`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5503)
selects.

[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15204)
picks it for `-` when the scope's float mode is `.optimized`. That choice reads the float mode
alone, so an integer `-` in such a scope gets this tag too when runtime safety is off; with safety
on, an integer `-` becomes `sub_safe`.

Compile-time evaluation operates in strict mode (see
[Floating Point Operations](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1123)),
so the difference shows only at runtime.

## Related

- [`sub`](sub.md) -- `-` in the default `.strict` float mode.
- [`add_optimized`](add_optimized.md), [`mul_optimized`](mul_optimized.md) -- the other optimized
  float arithmetic.
