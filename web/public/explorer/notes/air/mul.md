# `mul` -- **Mul**tiplication

> Float or integer multiplication. For integers, wrapping is illegal behavior. Both operands are
> guaranteed to be the same type, and the result type is the same as both operands. Uses the
> `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L102).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `*` Multiplication. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15207)
analyzes the ZIR instruction `mul` it produces into this one.

Sema emits `mul` when runtime safety is off for the scope. With safety on, an integer `*` becomes
`mul_safe`, and in a scope whose float mode is `.optimized`, Sema picks `mul_optimized`.

When both operands are known at compile time, Sema computes the product, and an integer overflow
is a compile error:

```zig
@as(u8, 20) * 20
```

## Related

- [`mul_safe`](mul_safe.md) -- `*` with runtime safety on, which panics on overflow.
- [`mul_optimized`](mul_optimized.md) -- `*` under `@setFloatMode(.optimized)`.
- [`mul_wrap`](mul_wrap.md) -- `*%`, which wraps.
- [`mul_sat`](mul_sat.md) -- `*|`, which saturates.
- [`mul_with_overflow`](mul_with_overflow.md) -- `@mulWithOverflow`, which also returns the
  overflow bit.
- [`add`](add.md), [`sub`](sub.md) -- the other arithmetic where overflow is illegal behavior.
