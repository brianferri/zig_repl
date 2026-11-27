# `sub_sat` -- **Sub**traction, **Sat**urating

> Saturating integer subtraction. Both operands are guaranteed to be the same type, and the result
> type is the same as both operands. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L97).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `-|` Saturating Subtraction. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15206)
analyzes the ZIR instruction `sub_sat` it produces into this one.

A difference past the type's range clamps to its minimum or maximum value. Sema emits the same tag
with runtime safety on or off. For `3 -| 5` on a `u8`, the difference written in 9 bits:

```
bit            8   7   6   5   4   3   2   1   0
a = 3              0   0   0   0   0   0   1   1
b = 5              0   0   0   0   0   1   0   1
            ------------------------------------
a - b = -2     1   1   1   1   1   1   1   1   0
                 [    the 8 bits a u8 holds     ]
a -| b = 0         0   0   0   0   0   0   0   0
```

The borrow out of bit 7 means the difference is below 0, the smallest `u8`, so `-|` returns 0.

```zig
@as(u8, 3) -| 5
```

## Related

- [`sub`](sub.md) -- `-`, where overflow is illegal behavior.
- [`sub_wrap`](sub_wrap.md) -- `-%`, which wraps.
- [`add_sat`](add_sat.md), [`mul_sat`](mul_sat.md), [`shl_sat`](shl_sat.md) -- the other
  saturating arithmetic.
