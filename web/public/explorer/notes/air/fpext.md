# `fpext` -- **F**loating-**P**oint **Ext**end

> Convert from a float type to a wider one. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L635).
The name is LLVM's [`fpext`](https://releases.llvm.org/23.1.0/docs/LangRef.html#i-fpext)
instruction, which "extends a floating-point value to a larger floating-point value". [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L28667)
emits it when it coerces a runtime float to a wider float type, the [float widening](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3567)
coercion. A `@floatCast` to a wider type goes through the same coercion.

The coercion applies only to a type that "can represent every value of the old type", so the
conversion is exact. When a
[soft-float feature](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L232)
covers the operand or result type, Legalize replaces it with a
[`legalize_compiler_rt_call`](legalize_compiler_rt_call.md). Widening `f32` `0.1` preserves the
`f32` approximation:

```zig
@as(f64, @as(f32, 0.1))
```

## Related

- [`fptrunc`](fptrunc.md) -- converts to a smaller float type.
- [`int_cast`](int_cast.md) -- the integer widening coercion.
