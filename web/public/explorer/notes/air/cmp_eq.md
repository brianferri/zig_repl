# `cmp_eq` -- **C**o**mp**are **Eq**ual

> `==`. Result type is always bool. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L469).
The comparison tags come from a `std.math.CompareOperator` through [`fromCmpOp`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L1036);
this one from [`.eq`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/math.zig#L1624),
"Equal (`==`)". The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `==` Equality, and [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1174)
analyzes the ZIR instruction `cmp_eq` it produces into this one.

[`zirCmpEq`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15584)
covers more types than the ordering comparisons: error sets, a tagged union against its tag, and
any type that compares with itself, such as `bool`. A comparison with `null` becomes a null test,
and one between a runtime `bool` and a comptime-known one becomes the operand or its `not`.
Numbers follow the rules of `cmp_lt`, and two vectors compare with `cmp_vector`. In a scope whose
float mode is `.optimized`, Sema picks `cmp_eq_optimized`, for integers too.

```zig
@as(u32, 7) == 7
```

```zig
@as(f32, 0.0) == -@as(f32, 0.0)
```

## Related

- [`cmp_neq`](cmp_neq.md) -- `!=`.
- [`cmp_lt`](cmp_lt.md), [`cmp_lte`](cmp_lte.md), [`cmp_gt`](cmp_gt.md), [`cmp_gte`](cmp_gte.md)
  -- the ordering comparisons.
- [`cmp_eq_optimized`](cmp_eq_optimized.md) -- `==` under `@setFloatMode(.optimized)`.
- [`is_null`](is_null.md) -- the null test `== null` becomes.
- [`not`](not.md) -- what `x == false` becomes.
