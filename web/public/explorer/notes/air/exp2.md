# `exp2` -- **Exp**onential, Base **2**

> Base 2 exponential of a floating point number. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L423).
The doc comment names it: the base 2 exponential. It is the builtin [`@exp2`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5747),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1310)
analyzes into this one.

[`unaryMath`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L19791)
accepts a float or a vector of floats, and computes a comptime-known operand itself.

```zig
@exp2(@as(f64, 10))
```

## Related

- [`exp`](exp.md) -- `@exp`, base e.
- [`log2`](log2.md) -- `@log2`, the base 2 logarithm.
