# `cmp_eq_optimized` -- **C**o**mp**are **Eq**ual, **Optimized** float mode

> Same as `cmp_eq` with optimized float mode.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L471).
It is `cmp_eq`, from `std.math.CompareOperator.eq`, in the `.optimized` float mode [`@setFloatMode`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5503)
selects.

[`fromCmpOp`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L1036)
returns it for `.eq` when Sema passes `block.float_mode == .optimized`. Sema reads the float mode
alone, so in such a scope an integer `==` produces this tag as well. Sema also emits it directly
in the safety check of `@divExact` on floats in that mode. The langref lets operations in that
mode assume the operands aren't NaN or an infinity, and treat the sign of zero as insignificant.

Compile-time evaluation operates in strict mode (see
[Floating Point Operations](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1123)),
so the difference shows only at runtime.

## Related

- [`cmp_eq`](cmp_eq.md) -- `==` in the default `.strict` float mode.
- [`cmp_neq_optimized`](cmp_neq_optimized.md) -- `!=` in the same mode.
