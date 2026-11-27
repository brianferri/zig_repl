# `add` -- **Add**ition

> Float or integer addition. For integers, wrapping is illegal behavior. Both operands are
> guaranteed to be the same type, and the result type is the same as both operands. Uses the
> `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L48).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `+` Addition. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15201)
analyzes the ZIR instruction `add` it produces into this one.

Sema emits `add` when runtime safety is off for the scope. With safety on, an integer `+` becomes
`add_safe`, and in a scope whose float mode is `.optimized`, Sema picks `add_optimized`. A `for`
loop's index increment is the ZIR instruction `add_unsafe`
([AstGen](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/zig/AstGen.zig#L7020)),
which Sema lowers to `add` even with safety on.

When both operands are known at compile time, Sema computes the sum, and an integer overflow is a
compile error:

```zig
@as(u8, 200) + 100
```

## Related

- [`add_safe`](add_safe.md) -- `+` with runtime safety on, which panics on overflow.
- [`add_optimized`](add_optimized.md) -- `+` under `@setFloatMode(.optimized)`.
- [`add_wrap`](add_wrap.md) -- `+%`, which wraps.
- [`add_sat`](add_sat.md) -- `+|`, which saturates.
- [`add_with_overflow`](add_with_overflow.md) -- `@addWithOverflow`, which also returns the
  overflow bit.
- [`sub`](sub.md), [`mul`](mul.md) -- the other arithmetic where overflow is illegal behavior.
