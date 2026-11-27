# `int_from_float_optimized_safe` -- **Int**eger **from** **Float**, **Optimized**, **Safe**

> Same as `int_from_float_optimized`, but with a safety check that the operand is in bounds.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L769).
The name is [`int_from_float`](int_from_float.md) with both suffixes: `optimized` for the float
mode [`@setFloatMode(.optimized)`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5503)
selects, `safe` for runtime safety.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L21249)
picks it for a runtime `@intFromFloat`, or a rounding builtin with an integer result type, when the
block wants safety and the float mode is `.optimized`.

A failing check is
[Out of Bounds Float to Integer Cast](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L6448).
The Legalize feature
[`expand_int_from_float_optimized_safe`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L172)
replaces it with an explicit check that calls the panic function on failure.

## Related

- [`int_from_float_safe`](int_from_float_safe.md) -- the same in strict float mode.
- [`int_from_float_optimized`](int_from_float_optimized.md) -- the unchecked conversion.
