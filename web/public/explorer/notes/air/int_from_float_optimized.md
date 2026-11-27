# `int_from_float_optimized` -- **Int**eger **from** **Float**, **Optimized**

> Same as `int_from_float` with optimized float mode.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L765).
The name is [`int_from_float`](int_from_float.md) plus `optimized`, the float mode [`@setFloatMode(.optimized)`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5503)
selects. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L21254)
picks it for a runtime `@intFromFloat`, or a rounding builtin with an integer result type, in a
scope with that float mode, when runtime safety is off.

Among other things, the langref lets optimized float operations "Assume the arguments and result
are not NaN" and "Assume the arguments and result are not +/-Inf".

## Related

- [`int_from_float`](int_from_float.md) -- the same in strict float mode.
- [`int_from_float_optimized_safe`](int_from_float_optimized_safe.md) -- the same with the bounds
  check.
- [`reduce_optimized`](reduce_optimized.md) -- another optimized-mode tag.
