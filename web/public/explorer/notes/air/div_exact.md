# `div_exact` -- **Div**ision, **Exact**

> Integer or float division. If a remainder would be produced, illegal behavior occurs. For
> integers, overflow is illegal behavior. Both operands are guaranteed to be the same type, and
> the result type is the same as both operands. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L159).
The langref calls [`@divExact`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4851)
exact division. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14190)
analyzes the ZIR instruction `div_exact` it produces into this one.

Sema emits it for `@divExact` only when runtime safety is off. With safety on,
[Sema emits a `div_trunc`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14149)
and checks that the remainder is zero: a `rem` compared with zero for integers, the quotient
compared with its `floor` for floats. Sema also emits `div_exact` for
[pointer subtraction](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15128),
dividing the distance in bytes by the element size.

For -8 and -7 divided by 2, each `*` marks the exact quotient:

```
                       -4    -3    -2    -1     0     1     2     3     4
                      --+-----+-----+-----+-----+-----+-----+-----+-----+--
@divExact(-8, 2) = -4   *
@divExact(-7, 2)           *
```

-8 / 2 lands on -4, an integer, so there is nothing to round. -7 / 2 lands on -3.5, between two
integers. At compile time a remainder is an error:

```zig
@divExact(@as(i32, -8), 2)
```

```zig
@divExact(@as(i32, -7), 2)
```

## Related

- [`div_exact_optimized`](div_exact_optimized.md) -- `@divExact` on floats under
  `@setFloatMode(.optimized)`.
- [`div_trunc`](div_trunc.md), [`rem`](rem.md) -- the division and remainder Sema checks with
  when runtime safety is on.
- [`div_floor`](div_floor.md), [`div_ceil`](div_ceil.md) -- the other rounding of division.
- [`shr_exact`](shr_exact.md) -- `@shrExact`, the exact right shift.
