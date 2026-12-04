# `fptrunc` -- **F**loating-**P**oint **Trunc**ate

> Convert from a float type to a smaller one. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L632).
The name is LLVM's [`fptrunc`](https://releases.llvm.org/23.1.0/docs/LangRef.html#i-fptrunc)
instruction, which truncates a floating-point value to a smaller floating-point type. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L9671)
emits it for a runtime [`@floatCast`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5049)
to a type with fewer bits; a `@floatCast` to a wider type coerces, which emits [`fpext`](fpext.md).

The precision the smaller type can't represent is lost: the example's result drifts from `0.1` in
the ninth digit. When a
[soft-float feature](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L232)
covers the operand or result type, Legalize replaces it with a
[`legalize_compiler_rt_call`](legalize_compiler_rt_call.md).

```zig
@as(f32, @floatCast(@as(f64, 0.1)))
```

## Related

- [`fpext`](fpext.md) -- converts to a wider float type.
- [`trunc`](trunc.md) -- drops the high bits of an integer.
- [`int_from_float`](int_from_float.md), [`float_from_int`](float_from_int.md) -- convert between
  floats and integers.
