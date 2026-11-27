# `mul_wrap` -- **Mul**tiplication, **Wrap**ping

> Twos complement wrapping integer multiplication. Both operands are guaranteed to be the same
> type, and the result type is the same as both operands. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L119).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `*%` Wrapping Multiplication. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15208)
analyzes the ZIR instruction `mulwrap` it produces into this one.

The result is the product modulo 2 to the power of the type's bit count. For `20 *% 20` on a
`u8`, whose full product takes up to 16 bits:

```
bit            15  14  13  12  11  10   9   8   7   6   5   4   3   2   1   0
a = 20                                          0   0   0   1   0   1   0   0
b = 20                                          0   0   0   1   0   1   0   0
             ----------------------------------------------------------------
a * b = 400     0   0   0   0   0   0   0   1   1   0   0   1   0   0   0   0
                                              [    the 8 bits a u8 holds     ]
a *% b = 144                                    1   0   0   1   0   0   0   0
```

`*%` drops bits 8 to 15: 400 mod 256 = 144.

```zig
@as(u8, 20) *% 20
```

## Related

- [`mul`](mul.md) -- `*`, where overflow is illegal behavior.
- [`mul_sat`](mul_sat.md) -- `*|`, which saturates.
- [`mul_with_overflow`](mul_with_overflow.md) -- `@mulWithOverflow`, which also returns the
  overflow bit.
- [`add_wrap`](add_wrap.md), [`sub_wrap`](sub_wrap.md) -- the other wrapping arithmetic.
