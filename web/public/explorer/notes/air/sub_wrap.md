# `sub_wrap` -- **Sub**traction, **Wrap**ping

> Twos complement wrapping integer subtraction. Both operands are guaranteed to be the same type,
> and the result type is the same as both operands. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L92).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `-%` Wrapping Subtraction. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15205)
analyzes the ZIR instruction `subwrap` it produces into this one.

The result is the difference modulo 2 to the power of the type's bit count. Wrapping negation
`-%x` is
[wrapping subtraction from zero](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L13961),
so it produces this tag as well.

For `3 -% 5` on a `u8`, subtracted a bit at a time from bit 0, the difference written in 9 bits:

```
bit             8   7   6   5   4   3   2   1   0
borrow          1   1   1   1   1   1   0   0
a = 3               0   0   0   0   0   0   1   1
b = 5               0   0   0   0   0   1   0   1
             ------------------------------------
a - b = -2      1   1   1   1   1   1   1   1   0
                  [      the 8 bits of a u8      ]
a -% b = 254        1   1   1   1   1   1   1   0
```

Bit 7 borrows from bit 8, outside the type, and `-%` drops it: -2 mod 256 = 254.

```zig
@as(u8, 3) -% 5
```

```zig
-%@as(i8, -128)
```

## Related

- [`sub`](sub.md) -- `-`, where overflow is illegal behavior.
- [`sub_sat`](sub_sat.md) -- `-|`, which saturates.
- [`sub_with_overflow`](sub_with_overflow.md) -- `@subWithOverflow`, which also returns the
  overflow bit.
- [`add_wrap`](add_wrap.md), [`mul_wrap`](mul_wrap.md) -- the other wrapping arithmetic.
