# `cmp_gt` -- **C**o**mp**are **G**reater **T**han

> `>`. Result type is always bool. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L479).
The comparison tags come from a `std.math.CompareOperator` through
[`fromCmpOp`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L1036);
this one from
[`.gt`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/math.zig#L1628),
"Greater than (`>`)". The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `>` Greater Than, and
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1176)
analyzes the ZIR instruction `cmp_gt` it produces into this one.

Numbers of any integer and float types compare with each other by the rules of `cmp_lt`, and two
vectors compare with `cmp_vector`. In a scope whose float mode is `.optimized`, Sema picks
`cmp_gt_optimized`, for integers too.

```zig
4 > 3
```

```zig
@as(u64, 1 << 40) > @as(u8, 255)
```

## Related

- [`cmp_lt`](cmp_lt.md), [`cmp_lte`](cmp_lte.md), [`cmp_gte`](cmp_gte.md) -- the other ordering
  comparisons.
- [`cmp_eq`](cmp_eq.md), [`cmp_neq`](cmp_neq.md) -- the equality comparisons.
- [`cmp_gt_optimized`](cmp_gt_optimized.md) -- `>` under `@setFloatMode(.optimized)`.
- [`cond_br`](cond_br.md) -- branches on the `bool` a comparison produces.
