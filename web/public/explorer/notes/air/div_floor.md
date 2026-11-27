# `div_floor` -- **Div**ision, **Floor**ing

> Flooring integer or float division. For integers, wrapping is illegal behavior. Both operands
> are guaranteed to be the same type, and the result type is the same as both operands. Uses the
> `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L143).
The langref calls [`@divFloor`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4864)
floored division. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14258)
analyzes the ZIR instruction `div_floor` it produces into this one.

The quotient rounds toward negative infinity, so it differs from `div_trunc` when the signs of the
operands differ and the division leaves a remainder. With runtime safety on, Sema puts checks for
an integer divisor of zero and for the signed overflow of the minimum value divided by -1 ahead of
it.

For -7 and 7 divided by 2, each `*` marks the exact quotient, -3.5 or 3.5, and the arrow goes to
the integer `@divFloor` returns:

```
                       -4    -3    -2    -1     0     1     2     3     4
                      --+-----+-----+-----+-----+-----+-----+-----+-----+--
@divFloor(-7, 2) = -4   <--*
@divFloor(7, 2) = 3                                               <--*
```

Both arrows point left. For 3.5 that is toward zero, as `@divTrunc` goes; for -3.5 it is away
from zero, to -4.

```zig
@divFloor(@as(i32, -7), 2)
```

## Related

- [`div_floor_optimized`](div_floor_optimized.md) -- `@divFloor` on floats under
  `@setFloatMode(.optimized)`.
- [`mod`](mod.md) -- `@mod`, the remainder of floored division.
- [`div_trunc`](div_trunc.md), [`div_ceil`](div_ceil.md), [`div_exact`](div_exact.md) -- the
  other rounding of division.
- [`floor`](floor.md) -- `@floor`, rounding a float down.
