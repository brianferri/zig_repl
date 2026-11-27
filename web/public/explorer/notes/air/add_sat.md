# `add_sat` -- **Add**ition, **Sat**urating

> Saturating integer addition. Both operands are guaranteed to be the same type, and the result
> type is the same as both operands. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L70).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `+|` Saturating Addition. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15203)
analyzes the ZIR instruction `add_sat` it produces into this one.

A sum past the type's range clamps to its maximum or minimum value. Sema emits the same tag with
runtime safety on or off. For `200 +| 100` on a `u8`:

```
bit             8   7   6   5   4   3   2   1   0
a = 200             1   1   0   0   1   0   0   0
b = 100             0   1   1   0   0   1   0   0
             ------------------------------------
a + b = 300     1   0   0   1   0   1   1   0   0
                  [    the 8 bits a u8 holds     ]
a +| b = 255        1   1   1   1   1   1   1   1
```

The sum needs bit 8, outside the type, so it is past 255, the largest `u8`, and `+|` returns
255 with every bit set.

```zig
@as(u8, 200) +| 100
```

```zig
@as(i8, -100) +| -100
```

## Related

- [`add`](add.md) -- `+`, where overflow is illegal behavior.
- [`add_wrap`](add_wrap.md) -- `+%`, which wraps.
- [`sub_sat`](sub_sat.md), [`mul_sat`](mul_sat.md), [`shl_sat`](shl_sat.md) -- the other
  saturating arithmetic.
