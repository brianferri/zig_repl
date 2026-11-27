# `int_from_float` -- **Int**eger **from** **Float**

> Given a float operand, return the integer with the closest mathematical meaning. Uses the `ty_op`
> field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L763).
The name is the builtin's, [`@intFromFloat`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5223),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L21255)
turns into this one for a runtime operand when runtime safety is off and the float mode is
`.strict`.

The langref marks `@intFromFloat` deprecated and equivalent to `@trunc`. `@round`, `@floor`,
`@ceil` and `@trunc` with an integer result type also end in this instruction
([Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L21378)),
the first three after a [`round`](round.md), [`floor`](floor.md) or [`ceil`](ceil.md). The
conversion itself drops the fraction:

```zig
@as(i32, @intFromFloat(@as(f32, -3.75)))
```

## Related

- [`int_from_float_safe`](int_from_float_safe.md) -- the same, checking that the value fits.
- [`int_from_float_optimized`](int_from_float_optimized.md) -- the same in optimized float mode.
- [`float_from_int`](float_from_int.md) -- the conversion the other way.
- [`floor`](floor.md), [`trunc_float`](trunc_float.md) -- the rounding before it.
