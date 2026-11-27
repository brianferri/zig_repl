# `div_float` -- **Div**ision, **Float**

> Float division. Both operands are guaranteed to be the same type, and the result type is the
> same as both operands. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L129).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `/` Division. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14089)
analyzes the ZIR instruction `div` into this one when the operands are floats.

A `/` on unsigned integers becomes `div_trunc`. On signed integers whose values aren't both known
at compile time, Sema fails with "signed integers must use @divTrunc, @divFloor, @divCeil, or
@divExact". In the default `.strict` float mode, dividing a float by zero is defined and gives an
infinity:

```zig
@as(f32, 7) / 2
```

```zig
@as(f32, 1) / 0
```

## Related

- [`div_float_optimized`](div_float_optimized.md) -- `/` on floats under
  `@setFloatMode(.optimized)`.
- [`div_trunc`](div_trunc.md) -- `/` on unsigned integers, and `@divTrunc`.
- [`div_floor`](div_floor.md), [`div_ceil`](div_ceil.md), [`div_exact`](div_exact.md) -- the
  other rounding of division.
- [`rem`](rem.md), [`mod`](mod.md) -- the remainder that goes with a division.
