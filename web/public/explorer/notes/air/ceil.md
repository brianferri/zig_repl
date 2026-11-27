# `ceil` -- **Ceil**ing

> Ceiling: rounds a floating pointer number up to the nearest integer. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L442).
The doc comment names it: the ceiling. It is the builtin [`@ceil`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5812),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1315)
analyzes into this one.

The result is the smallest integral value not less than the operand, still a float. When `@ceil`
has an integer result type, AstGen emits a `round_op`, and
[`zirRoundCast`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig)
emits a `ceil` followed by an `int_from_float`. Legalize's `expand_div_ceil` expands a float
`div_ceil` into a division followed by `ceil`.

```zig
@ceil(@as(f32, -2.5))
```

## Related

- [`floor`](floor.md), [`round`](round.md), [`trunc_float`](trunc_float.md) -- the other rounding
  to an integer.
- [`div_ceil`](div_ceil.md) -- `@divCeil`, ceiled division.
- [`int_from_float`](int_from_float.md) -- converts the rounded float to an integer.
