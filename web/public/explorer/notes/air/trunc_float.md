# `trunc_float` -- **Trunc**ate, **Float**

> Rounds a floating pointer number to the nearest integer towards zero. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L448).
It is the builtin [`@trunc`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5823)
on a float; the ZIR instruction `trunc` [becomes `trunc_float`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1317),
a name apart from AIR's `trunc`, which truncates the higher bits of an integer.

The result is still a float. When `@trunc` has an integer result type, AstGen emits a
`round_op`, and
[`zirRoundCast`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig)
passes the operand straight to `int_from_float`.

```zig
@trunc(@as(f32, -2.5))
```

## Related

- [`floor`](floor.md), [`ceil`](ceil.md), [`round`](round.md) -- the other rounding to an
  integer.
- [`trunc`](trunc.md) -- truncates the higher bits of an integer.
- [`div_trunc`](div_trunc.md) -- `@divTrunc`, truncated division.
