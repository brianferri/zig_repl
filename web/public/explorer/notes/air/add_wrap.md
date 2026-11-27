# `add_wrap` -- **Add**ition, **Wrap**ping

> Twos complement wrapping integer addition. Both operands are guaranteed to be the same type,
> and the result type is the same as both operands. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L65).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `+%` Wrapping Addition. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15202)
analyzes the ZIR instruction `addwrap` it produces into this one.

The result is the sum modulo 2 to the power of the type's bit count. For `200 +% 100` on a `u8`,
added a bit at a time from bit 0:

```
bit            8   7   6   5   4   3   2   1   0
carry          1   1   0   0   0   0   0   0
a = 200            1   1   0   0   1   0   0   0
b = 100            0   1   1   0   0   1   0   0
            ------------------------------------
a + b = 300    1   0   0   1   0   1   1   0   0
                 [    the 8 bits a u8 holds     ]
a +% b = 44        0   0   1   0   1   1   0   0
```

The carry out of bit 7 lands in bit 8, outside the type, and `+%` drops it: 300 mod 256 = 44.

```zig
@as(u8, 200) +% 100
```

## Related

- [`add`](add.md) -- `+`, where overflow is illegal behavior.
- [`add_sat`](add_sat.md) -- `+|`, which saturates.
- [`add_with_overflow`](add_with_overflow.md) -- `@addWithOverflow`, which also returns the
  overflow bit.
- [`sub_wrap`](sub_wrap.md), [`mul_wrap`](mul_wrap.md) -- the other wrapping arithmetic.
