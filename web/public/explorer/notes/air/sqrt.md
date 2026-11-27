# `sqrt` -- **Sq**uare **R**oo**t**

> Square root of a floating point number. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L408).
The doc comment names it: the square root. It is the builtin [`@sqrt`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5694),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1305)
analyzes into this one.

[`unaryMath`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L19791)
accepts a float or a vector of floats, and computes a comptime-known operand itself. The langref
says it uses a dedicated hardware instruction when available.

```zig
@sqrt(@as(f64, 2))
```

## Related

- [`exp`](exp.md), [`log`](log.md) -- the other float functions of one operand.
- [`abs`](abs.md) -- `@abs`.
