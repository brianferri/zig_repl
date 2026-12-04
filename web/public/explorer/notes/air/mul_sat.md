# `mul_sat` -- **Mul**tiplication, **Sat**urating

> Saturating integer multiplication. Both operands are guaranteed to be the same type, and the
> result type is the same as both operands. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L124).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `*|` Saturating Multiplication. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15209)
analyzes the ZIR instruction `mul_sat` it produces into this one.

A product past the type's range clamps to its maximum or minimum value. Sema emits the same tag
with runtime safety on or off. For `20 *| 20` on a `u8`, whose full product takes up to 16 bits:

```
bit            15  14  13  12  11  10   9   8   7   6   5   4   3   2   1   0
a = 20                                          0   0   0   1   0   1   0   0
b = 20                                          0   0   0   1   0   1   0   0
             ----------------------------------------------------------------
a * b = 400     0   0   0   0   0   0   0   1   1   0   0   1   0   0   0   0
                                              [      the 8 bits of a u8      ]
a *| b = 255                                    1   1   1   1   1   1   1   1
```

Bit 8 of the product is set, so it is past 255, the largest `u8`, and `*|` returns 255.

```zig
@as(u8, 20) *| 20
```

## Related

- [`mul`](mul.md) -- `*`, where overflow is illegal behavior.
- [`mul_wrap`](mul_wrap.md) -- `*%`, which wraps.
- [`add_sat`](add_sat.md), [`sub_sat`](sub_sat.md), [`shl_sat`](shl_sat.md) -- the other
  saturating arithmetic.
