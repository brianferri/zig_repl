# `cmp_neq` -- **C**o**mp**are **N**ot **Eq**ual

> `!=`. Result type is always bool. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L484).
The comparison tags come from a `std.math.CompareOperator` through
[`fromCmpOp`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L1036);
this one from
[`.neq`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/math.zig#L1630),
"Not equal (`!=`)". The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `!=` Inequality, and
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1177)
analyzes the ZIR instruction `cmp_neq` it produces into this one.

It covers the same types as `cmp_eq`. A comparison with `null` becomes a non-null test, and
`x != true` on a runtime `bool` becomes `not(x)`. Sema also emits `cmp_neq` in safety checks,
such as the test for a zero divisor. In a scope whose float mode is `.optimized`, Sema picks
`cmp_neq_optimized`, for integers too.

```zig
@as(u32, 7) != 7
```

## Related

- [`cmp_eq`](cmp_eq.md) -- `==`.
- [`cmp_lt`](cmp_lt.md), [`cmp_lte`](cmp_lte.md), [`cmp_gt`](cmp_gt.md), [`cmp_gte`](cmp_gte.md)
  -- the ordering comparisons.
- [`cmp_neq_optimized`](cmp_neq_optimized.md) -- `!=` under `@setFloatMode(.optimized)`.
- [`is_non_null`](is_non_null.md) -- the test `!= null` becomes.
