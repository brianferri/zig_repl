# `cmp_neq_optimized` -- **C**o**mp**are **N**ot **Eq**ual, **Optimized** float mode

> Same as `cmp_neq` with optimized float mode.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L486).
It is `cmp_neq`, from `std.math.CompareOperator.neq`, in the `.optimized` float mode [`@setFloatMode`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5503)
selects.

[`fromCmpOp`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L1036)
returns it for `.neq` when Sema passes `block.float_mode == .optimized`. Sema reads the float
mode alone, so in such a scope an integer `!=` produces this tag as well. Sema also emits it
directly to test a float divisor against zero, in the division safety checks of that mode. The
langref lets operations in that mode assume the operands aren't NaN or an infinity.

Compile-time evaluation operates in strict mode (see
[Floating Point Operations](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1123)),
so the difference shows only at runtime.

## Related

- [`cmp_neq`](cmp_neq.md) -- `!=` in the default `.strict` float mode.
- [`cmp_eq_optimized`](cmp_eq_optimized.md) -- `==` in the same mode.
