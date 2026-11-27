# `shl_exact` -- **Sh**ift **L**eft, **Exact**

> Shift left; For unsigned integers, the shift produces a poison value if it shifts out any
> non-zero bits. For signed integers, the shift produces a poison value if it shifts out any bits
> that disagree with the resultant sign bit. The rhs type may be a scalar version of the lhs type.
> Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L274).
It is named after the builtin [`@shlExact`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5543),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L13144)
analyzes into this one.

Sema emits `shl_exact` only when runtime safety is off. With safety on it
[emits a `shl_with_overflow`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L13121)
and checks that its overflow bit is 0. For the two `u8` operands below:

```
bit                9   8   7   6   5   4   3   2   1   0
a = 0b0011                 0   0   0   0   0   0   1   1
a shifted by 2     0   0   0   0   0   0   1   1   0   0
                 [ out  ]

b = 0b1100_0001            1   1   0   0   0   0   0   1
b shifted by 2     1   1   0   0   0   0   0   1   0   0
                 [ out  ]
```

The bits `a` shifts out are zeroes, so the result, 12, is the shifted value. `b` shifts out two
1 bits, and its shifted value, 772, doesn't fit a `u8`. At compile time, shifting out a bit that
changes the value is an error:

```zig
@shlExact(@as(u8, 0b0011), 2)
```

```zig
@shlExact(@as(u8, 0b1100_0001), 2)
```

## Related

- [`shl`](shl.md) -- `<<`, which drops the bits shifted out.
- [`shl_with_overflow`](shl_with_overflow.md) -- the check Sema uses with runtime safety on.
- [`shr_exact`](shr_exact.md) -- `@shrExact`, the exact right shift.
