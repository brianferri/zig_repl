# `div_trunc` -- **Div**ision, **Trunc**ating

> Truncating integer or float division. For integers, wrapping is illegal behavior. Both operands
> are guaranteed to be the same type, and the result type is the same as both operands. Uses the
> `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L136).
The langref calls [`@divTrunc`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4878)
truncated division. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14394)
analyzes the ZIR instruction `div_trunc` it produces into this one.

The quotient rounds toward zero. A `/` on unsigned integers
[produces it too](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14086).
With runtime safety on, Sema puts checks for an integer divisor of zero and for the signed
overflow of the minimum value divided by -1 ahead of it.

For -7 and 7 divided by 2, each `*` marks the exact quotient, -3.5 or 3.5, and the arrow goes to
the integer `@divTrunc` returns:

```
                       -4    -3    -2    -1     0     1     2     3     4
                      --+-----+-----+-----+-----+-----+-----+-----+-----+--
@divTrunc(-7, 2) = -3      *-->
@divTrunc(7, 2) = 3                                               <--*
```

Both arrows point toward zero, so a quotient's sign doesn't change how far it moves.

```zig
@divTrunc(@as(i32, -7), 2)
```

```zig
@as(u32, 7) / 2
```

## Related

- [`div_trunc_optimized`](div_trunc_optimized.md) -- `@divTrunc` on floats under
  `@setFloatMode(.optimized)`.
- [`rem`](rem.md) -- `@rem`, the remainder of truncated division.
- [`div_floor`](div_floor.md), [`div_ceil`](div_ceil.md), [`div_exact`](div_exact.md) -- the
  other rounding of division.
- [`div_float`](div_float.md) -- `/` on floats.
- [`trunc_float`](trunc_float.md) -- `@trunc`, rounding a float toward zero.
