# `shl_sat` -- **Sh**ift **L**eft, **Sat**urating

> Saturating integer shift left. `<<|`. The result is the same type as the `lhs`. The `rhs` must
> have the same vector shape as the `lhs`, but with any unsigned integer as the scalar type. The
> rhs type may be a scalar version of the lhs type. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L280).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `<<|` Saturating Bit Shift Left, and [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1347)
analyzes the ZIR instruction `shl_sat` it produces into this one.

A result past the type's range clamps to its maximum or minimum value. The shift amount may be
any unsigned integer type, wider than the log2 type `<<` requires; Sema
[clamps a comptime-known amount](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L13085)
to the bit count and gives it the smallest unsigned type that holds it. A runtime amount of a
signed type is a compile error.

For `0b0110_0000 <<| 2` on a `u8`:

```
bit                9   8   7   6   5   4   3   2   1   0
a = 0b0110_0000            0   1   1   0   0   0   0   0
a shifted by 2     0   1   1   0   0   0   0   0   0   0
                         [    the 8 bits a u8 holds     ]
a <<| 2 = 255              1   1   1   1   1   1   1   1
```

A 1 bit reaches bit 8, so the shifted value, 384, is past 255, the largest `u8`, and `<<|`
returns 255.

```zig
@as(u8, 0b0110_0000) <<| 2
```

```zig
@as(i8, -64) <<| 2
```

```zig
@as(u8, 1) <<| 200
```

## Related

- [`shl`](shl.md) -- `<<`, which drops the bits shifted out.
- [`add_sat`](add_sat.md), [`sub_sat`](sub_sat.md), [`mul_sat`](mul_sat.md) -- the other
  saturating arithmetic.
