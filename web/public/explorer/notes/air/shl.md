# `shl` -- **Sh**ift **L**eft

> Shift left. `<<` The rhs type may be a scalar version of the lhs type. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L268).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `<<` Bit Shift Left. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L13144)
analyzes the ZIR instruction `shl` it produces into this one.

The bits move toward the most significant end, zeroes fill in from the least significant end, and
bits shifted past the top are dropped. The shift amount has the log2 integer type of the left
operand's type, or is comptime-known. With runtime safety on, and a bit count that isn't a power
of two, Sema checks that the amount is below the bit count.

For `0b1100_0001 << 2` on a `u8`:

```
bit                9   8   7   6   5   4   3   2   1   0
a = 0b1100_0001            1   1   0   0   0   0   0   1
a shifted by 2     1   1   0   0   0   0   0   1   0   0
                         [      the 8 bits of a u8      ]
a << 2 = 4                 0   0   0   0   0   1   0   0
```

Bits 7 and 6 move to bits 9 and 8, outside the type, and `<<` drops them; zeroes fill bits 1
and 0.

```zig
@as(u8, 0b1100_0001) << 2
```

## Related

- [`shl_exact`](shl_exact.md) -- `@shlExact`, where shifting out bits is illegal behavior.
- [`shl_sat`](shl_sat.md) -- `<<|`, which saturates.
- [`shl_with_overflow`](shl_with_overflow.md) -- `@shlWithOverflow`, which also returns the
  overflow bit.
- [`shr`](shr.md) -- `>>`.
