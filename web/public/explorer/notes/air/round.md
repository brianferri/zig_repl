# `round` -- **Round**

> Rounds a floating pointer number to the nearest integer. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L445).
It is the builtin [`@round`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5834),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1316)
analyzes into this one.

The langref rounds halfway cases away from zero. The result is still a float. When `@round` has
an integer result type, AstGen emits a `round_op`, and
[`zirRoundCast`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig)
emits a `round` followed by an `int_from_float`.

```zig
@round(@as(f32, -2.5))
```

## Related

- [`floor`](floor.md), [`ceil`](ceil.md), [`trunc_float`](trunc_float.md) -- the other rounding
  to an integer.
- [`int_from_float`](int_from_float.md) -- converts the rounded float to an integer.
