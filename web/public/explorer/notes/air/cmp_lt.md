# `cmp_lt` -- **C**o**mp**are **L**ess **T**han

> `<`. Result type is always bool. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L459).
The comparison tags come from a `std.math.CompareOperator` through
[`fromCmpOp`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L1036);
this one from
[`.lt`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/math.zig#L1620),
"Less than (`<`)". The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `<` Less Than, and
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1172)
analyzes the ZIR instruction `cmp_lt` it produces into this one.

[`cmpNumeric`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L32172)
allows any combination of integer and float types, whatever their signedness, comptime-ness and
bit width. It casts mixed unsigned sizes to the larger integer, mixed signedness to a signed
integer one bit wider, and compares a float with an integer through the float's integer part.
Two vectors
compare with `cmp_vector`. In a scope whose float mode is `.optimized`, Sema picks
`cmp_lt_optimized`; that choice reads the float mode alone, so integer comparisons get it too.

```zig
3 < 4
```

```zig
@as(i8, -1) < @as(u8, 200)
```

## Related

- [`cmp_lte`](cmp_lte.md), [`cmp_gt`](cmp_gt.md), [`cmp_gte`](cmp_gte.md) -- the other ordering
  comparisons.
- [`cmp_eq`](cmp_eq.md), [`cmp_neq`](cmp_neq.md) -- the equality comparisons.
- [`cmp_lt_optimized`](cmp_lt_optimized.md) -- `<` under `@setFloatMode(.optimized)`.
- [`cmp_vector`](cmp_vector.md) -- compares two vectors element-wise.
- [`cond_br`](cond_br.md) -- branches on the `bool` a comparison produces.
