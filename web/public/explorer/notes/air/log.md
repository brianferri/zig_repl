# `log` -- Natural **Log**arithm

> Natural (base e) logarithm of a floating point number. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L426).
The doc comment names it: the natural logarithm. It is the builtin [`@log`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5757),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1311)
analyzes into this one.

[`unaryMath`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L19791)
accepts a float or a vector of floats, and computes a comptime-known operand itself.

```zig
@log(@as(f64, 1))
```

## Related

- [`log2`](log2.md), [`log10`](log10.md) -- the base 2 and base 10 logarithms.
- [`exp`](exp.md) -- `@exp`, its inverse.
