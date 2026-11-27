# `int_from_float_safe` -- **Int**eger **from** **Float**, **Safe**

> Same as `int_from_float`, but with a safety check that the operand is in bounds.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L767).
The name is [`int_from_float`](int_from_float.md) plus `safe`, the suffix of the tags Sema picks
when runtime safety is on.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L21250)
picks it for a runtime `@intFromFloat`, or a rounding builtin with an integer result type, when the
block wants safety and the float mode is `.strict`.

The check fails when the integer part doesn't fit the result type, which is
[Out of Bounds Float to Integer Cast](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L6448).
The Legalize feature
[`expand_int_from_float_safe`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L169)
replaces it with an explicit check that calls the panic function on failure. At compile time the
same check is a compile error:

```zig
@as(u8, @intFromFloat(@as(f32, 300.0)))
```

## Related

- [`int_from_float`](int_from_float.md) -- the unchecked conversion.
- [`int_from_float_optimized_safe`](int_from_float_optimized_safe.md) -- the same in optimized
  float mode.
- [`int_cast_safe`](int_cast_safe.md) -- the checked integer conversion.
