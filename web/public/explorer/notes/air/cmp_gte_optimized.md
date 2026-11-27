# `cmp_gte_optimized` -- **C**o**mp**are **G**reater **T**han or **E**qual, **Optimized** float mode

> Same as `cmp_gte` with optimized float mode.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L476).
It is `cmp_gte`, from `std.math.CompareOperator.gte`, in the `.optimized` float mode [`@setFloatMode`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5503)
selects.

[`fromCmpOp`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L1036)
returns it for `.gte` when Sema passes `block.float_mode == .optimized`. Sema reads the float
mode alone, so in such a scope an integer `>=` produces this tag as well. In that mode the langref
lets operations assume the operands aren't NaN or an infinity.

Compile-time evaluation operates in strict mode (see
[Floating Point Operations](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1123)),
so the difference shows only at runtime.

## Related

- [`cmp_gte`](cmp_gte.md) -- `>=` in the default `.strict` float mode.
- [`cmp_vector_optimized`](cmp_vector_optimized.md) -- the vector comparison in the same mode.
