# `floor` -- **Floor**

> Floor: rounds a floating pointer number down to the nearest integer. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L439).
It is the builtin [`@floor`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5801),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1314)
analyzes into this one.

The result is the largest integral value not greater than the operand, still a float. When
`@floor` has an integer result type, AstGen emits a `round_op`, and
[`zirRoundCast`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig)
emits a `floor` followed by an `int_from_float`. Sema's safety check for `@divExact` on floats
compares the quotient with its `floor`.

```zig
@floor(@as(f32, -2.5))
```

## Related

- [`ceil`](ceil.md), [`round`](round.md), [`trunc_float`](trunc_float.md) -- the other rounding
  to an integer.
- [`div_floor`](div_floor.md) -- `@divFloor`, floored division.
- [`int_from_float`](int_from_float.md) -- converts the rounded float to an integer.
