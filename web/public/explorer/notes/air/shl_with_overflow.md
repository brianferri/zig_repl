# `shl_with_overflow` -- **Sh**ift **L**eft **With** **Overflow**

> Integer left-shift with overflow. Both operands are guaranteed to be the same type, and the
> result is a tuple with .{res, ov}. The wrapped value is written to res and if an overflow
> happens, ov is 1. Otherwise ov is 0. Uses the `ty_pl` field. Payload is `Bin`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L227).
It is named after the builtin [`@shlWithOverflow`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5563),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14992)
analyzes into this one.

[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14814)
coerces the shift amount to the log2 integer type of the left operand's type (`u3` for a `u8`),
so the two operands have different types. When the shift amount or the left operand is a
comptime-known zero, Sema skips the instruction and builds the tuple from the left operand and an
overflow bit of 0. With runtime safety on, `@shlExact` uses this instruction to check for bits
shifted out.

For `@shlWithOverflow(@as(u8, 0b1100_0001), 2)`:

```
bit                9   8   7   6   5   4   3   2   1   0
a = 0b1100_0001            1   1   0   0   0   0   0   1
a shifted by 2     1   1   0   0   0   0   0   1   0   0
                 [ out  ]
res = 4                    0   0   0   0   0   1   0   0
```

`res` is the low 8 bits, what `<<` gives. The bits shifted out are 1s, so the shifted value
doesn't fit and the overflow bit is 1.

```zig
@shlWithOverflow(@as(u8, 0b1100_0001), 2)
```

## Related

- [`shl`](shl.md) -- `<<`, the shifted value alone.
- [`shl_exact`](shl_exact.md) -- `@shlExact`, which checks with this instruction under safety.
- [`add_with_overflow`](add_with_overflow.md), [`sub_with_overflow`](sub_with_overflow.md),
  [`mul_with_overflow`](mul_with_overflow.md) -- the other overflow builtins.
