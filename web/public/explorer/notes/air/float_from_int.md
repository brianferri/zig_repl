# `float_from_int` -- **Float** **from** **Int**eger

> Given an integer operand, return the float with the closest mathematical meaning. Uses the
> `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L772).
The name is the builtin's, [`@floatFromInt`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5057),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L21425)
turns into this one for a runtime operand.

Sema also emits it for the
[int to float coercion](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3575)
([Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L28680)),
which applies when the float's significand can represent every value of the integer type. The
langref calls the result "the closest floating point representation"; an integer too wide for the
significand rounds:

```zig
@as(f32, @floatFromInt(@as(u32, 16777217)))
```

## Related

- [`int_from_float`](int_from_float.md) -- the conversion the other way.
- [`fpext`](fpext.md), [`fptrunc`](fptrunc.md) -- convert between float types.
