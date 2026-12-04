# `cmp_vector` -- **C**o**mp**are **Vector**

> Conditional between two vectors. Result type is always a vector of bools. Uses the `ty_pl`
> field, payload is `VectorCmp`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L490).
The compiler doesn't spell the name out; like the other `cmp_` tags it compares, here two
vectors.

When both operands of `<`, `<=`, `==`, `>=`, `>` or `!=` are vectors,
[`cmpVector`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L32466)
resolves their peer type and emits this one. The
[`VectorCmp`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L1459)
payload contains both operands and the `std.math.CompareOperator` as an integer. Each element of the
result compares the matching elements. Sema also uses it in safety checks on vectors, reducing
the result with `reduce`. In a scope whose float mode is `.optimized`, Sema picks
`cmp_vector_optimized`, for integer vectors too. For the example below, lane 0 on the right:

```
lane        3      2      1      0
a           4      3      2      1
b           2      2      2      2
      ----------------------------
a < b   false  false  false   true
```

Only lane 0 has `a` below `b`.

```zig
@as(@Vector(4, u8), .{ 1, 2, 3, 4 }) < @as(@Vector(4, u8), .{ 2, 2, 2, 2 })
```

## Related

- [`cmp_vector_optimized`](cmp_vector_optimized.md) -- the vector comparison under
  `@setFloatMode(.optimized)`.
- [`cmp_lt`](cmp_lt.md), [`cmp_eq`](cmp_eq.md) and the other comparisons -- compare two scalars.
- [`reduce`](reduce.md) -- folds the vector of `bool`s into one.
