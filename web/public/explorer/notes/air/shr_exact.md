# `shr_exact` -- **Sh**ift **R**ight, **Exact**

> Shift right. The shift produces a poison value if it shifts out any non-zero bits. The rhs type
> may be a scalar version of the lhs type. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L264).
It is named after the builtin [`@shrExact`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5575),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L13241)
analyzes into this one.

Sema emits `shr_exact` only when runtime safety is off. With safety on it emits a plain `shr`,
[shifts the result back left](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L13259)
and checks that it equals the operand. For the two `u8` operands below, each shifted right by 2:

```
bit            7   6   5   4   3   2   1   0
a = 0b1100     0   0   0   0   1   1   0   0
                                     [ out  ]
a >> 2 = 3     0   0   0   0   0   0   1   1

b = 0b1101     0   0   0   0   1   1   0   1
                                     [ out  ]
```

`a` shifts out two zeroes, and shifting 3 back left gives `a` again. `b` shifts out a 1 bit. At
compile time, shifting out a 1 bit is an error:

```zig
@shrExact(@as(u8, 0b1100), 2)
```

```zig
@shrExact(@as(u8, 0b1101), 2)
```

## Related

- [`shr`](shr.md) -- `>>`, which drops the bits shifted out.
- [`shl_exact`](shl_exact.md) -- `@shlExact`, the exact left shift.
- [`div_exact`](div_exact.md) -- `@divExact`, the exact division.
