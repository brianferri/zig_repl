# `sub` -- **Sub**traction

> Float or integer subtraction. For integers, wrapping is illegal behavior. Both operands are
> guaranteed to be the same type, and the result type is the same as both operands. Uses the
> `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L75).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `-` Subtraction. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15204)
analyzes the ZIR instruction `sub` it produces into this one.

Sema emits `sub` when runtime safety is off for the scope. With safety on, an integer `-` becomes
`sub_safe`, and in a scope whose float mode is `.optimized`, Sema picks `sub_optimized`. Integer
negation `-x` is
[subtraction from zero](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L13940),
so it produces this tag as well.

When both operands are known at compile time, Sema computes the difference, and an integer
overflow is a compile error:

```zig
@as(u8, 3) - 5
```

## Related

- [`sub_safe`](sub_safe.md) -- `-` with runtime safety on, which panics on overflow.
- [`sub_optimized`](sub_optimized.md) -- `-` under `@setFloatMode(.optimized)`.
- [`sub_wrap`](sub_wrap.md) -- `-%`, which wraps.
- [`sub_sat`](sub_sat.md) -- `-|`, which saturates.
- [`sub_with_overflow`](sub_with_overflow.md) -- `@subWithOverflow`, which also returns the
  overflow bit.
- [`neg`](neg.md) -- float negation.
- [`add`](add.md), [`mul`](mul.md) -- the other arithmetic where overflow is illegal behavior.
