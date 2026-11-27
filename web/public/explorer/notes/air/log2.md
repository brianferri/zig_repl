# `log2` -- **Log**arithm, Base **2**

> Base 2 logarithm of a floating point number. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L429).
The doc comment names it: the base 2 logarithm. It is the builtin [`@log2`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5767),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1312)
analyzes into this one.

[`unaryMath`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L19791)
accepts a float or a vector of floats, and computes a comptime-known operand itself.

```zig
@log2(@as(f64, 1024))
```

## Related

- [`log`](log.md), [`log10`](log10.md) -- the natural and base 10 logarithms.
- [`exp2`](exp2.md) -- `@exp2`, its inverse.
