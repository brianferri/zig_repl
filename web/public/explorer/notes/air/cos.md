# `cos` -- **Cos**ine

> Cosine function on a floating point number. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L414).
The doc comment names it: the cosine function. It is the builtin [`@cos`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5715),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1307)
analyzes into this one.

The operand is in radians.
[`unaryMath`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L19791)
accepts a float or a vector of floats, and computes a comptime-known operand itself.

```zig
@cos(@as(f64, 0))
```

## Related

- [`sin`](sin.md), [`tan`](tan.md) -- the other trigonometric functions.
