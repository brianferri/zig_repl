# `mul_with_overflow` -- **Mul**tiplication **With** **Overflow**

> Integer multiplication with overflow. Both operands are guaranteed to be the same type, and the
> result is a tuple with .{res, ov}. The wrapped value is written to res and if an overflow
> happens, ov is 1. Otherwise ov is 0. Uses the `ty_pl` field. Payload is `Bin`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L222).
It is named after the builtin [`@mulWithOverflow`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5351),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14990)
analyzes into this one.

When one operand is a comptime-known zero or one, Sema skips the instruction and builds the tuple
from the known product and an overflow bit of 0. Legalize's `expand_mul_safe` also produces it, in
the overflow check it builds for `mul_safe`.

For `@mulWithOverflow(@as(u8, 20), 20)`, whose full product takes up to 16 bits:

```
bit             15  14  13  12  11  10   9   8   7   6   5   4   3   2   1   0
a = 20                                           0   0   0   1   0   1   0   0
b = 20                                           0   0   0   1   0   1   0   0
              ----------------------------------------------------------------
a * b = 400      0   0   0   0   0   0   0   1   1   0   0   1   0   0   0   0
               [     high 8 bits: ov = 1      ][          res = 144           ]
```

`res` is the low 8 bits, the product `*%` gives. For unsigned operands the overflow bit is 1 when
any of the high 8 bits is set.

```zig
@mulWithOverflow(@as(u8, 20), 20)
```

## Related

- [`mul_wrap`](mul_wrap.md) -- `*%`, the wrapped product alone.
- [`mul_safe`](mul_safe.md) -- the safety-checked `*` that Legalize expands into it.
- [`add_with_overflow`](add_with_overflow.md), [`sub_with_overflow`](sub_with_overflow.md),
  [`shl_with_overflow`](shl_with_overflow.md) -- the other overflow builtins.
