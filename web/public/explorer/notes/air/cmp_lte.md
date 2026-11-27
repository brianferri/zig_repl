# `cmp_lte` -- **C**o**mp**are **L**ess **T**han or **E**qual

> `<=`. Result type is always bool. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L464).
The comparison tags come from a `std.math.CompareOperator` through [`fromCmpOp`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L1036);
this one from [`.lte`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/math.zig#L1622),
"Less than or equal (`<=`)". The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `<=` Lesser or Equal, and [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1173)
analyzes the ZIR instruction `cmp_lte` it produces into this one.

Numbers of any integer and float types compare with each other by the rules of `cmp_lt`, and two
vectors compare with `cmp_vector`. In a scope whose float mode is `.optimized`, Sema picks
`cmp_lte_optimized`, for integers too.

```zig
@as(f32, 1.5) <= @as(u32, 2)
```

## Related

- [`cmp_lt`](cmp_lt.md), [`cmp_gt`](cmp_gt.md), [`cmp_gte`](cmp_gte.md) -- the other ordering
  comparisons.
- [`cmp_eq`](cmp_eq.md), [`cmp_neq`](cmp_neq.md) -- the equality comparisons.
- [`cmp_lte_optimized`](cmp_lte_optimized.md) -- `<=` under `@setFloatMode(.optimized)`.
