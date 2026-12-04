# `mul_add` -- **Mul**tiply-**Add**

> Computes `(a * b) + c`, but only rounds once. Uses the `pl_op` field with payload `Bin`. The
> operand is the addend. The mulends are lhs and rhs.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L911).
The name is the builtin's, [`@mulAdd`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4629),
which the langref calls a "Fused multiply-add"; [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L23906)
turns it into this one for runtime operands.

Rounding once is what sets it apart from a multiply followed by an add: in `f32`, `0.1 * 10.0`
rounds to exactly `1.0`, so `0.1 * 10.0 - 1.0` is `0`, while the fused form preserves the product's
error:

```zig
@mulAdd(f32, 0.1, 10.0, -1.0)
```

## Related

- [`mul`](mul.md), [`add`](add.md) -- the two operations, each rounded.
- [`legalize_compiler_rt_call`](legalize_compiler_rt_call.md) -- what soft-float targets call for
  it.
