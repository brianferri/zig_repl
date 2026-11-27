# `log10` -- **Log**arithm, Base **10**

> Base 10 logarithm of a floating point number. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L432).
The doc comment names it: the base 10 logarithm. It is the builtin [`@log10`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5777),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1313)
analyzes into this one.

[`unaryMath`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L19791)
accepts a float or a vector of floats, and computes a comptime-known operand itself.

```zig
@log10(@as(f64, 1000))
```

## Related

- [`log`](log.md), [`log2`](log2.md) -- the natural and base 2 logarithms.
