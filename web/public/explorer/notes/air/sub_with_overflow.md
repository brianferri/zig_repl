# `sub_with_overflow` -- **Sub**traction **With** **Overflow**

> Integer subtraction with overflow. Both operands are guaranteed to be the same type, and the
> result is a tuple with .{res, ov}. The wrapped value is written to res and if an overflow
> happens, ov is 1. Otherwise ov is 0. Uses the `ty_pl` field. Payload is `Bin`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L217).
It is named after the builtin [`@subWithOverflow`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5847),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14991)
analyzes into this one.

When the right operand is a comptime-known zero, Sema skips the instruction and builds the tuple
from the left operand and an overflow bit of 0. Legalize's `expand_sub_safe` also produces it, in
the overflow check it builds for `sub_safe`.

For `@subWithOverflow(@as(u8, 3), 5)`, subtracted a bit at a time from bit 0:

```
bit            8   7   6   5   4   3   2   1   0
borrow         1   1   1   1   1   1   0   0
a = 3              0   0   0   0   0   0   1   1
b = 5              0   0   0   0   0   1   0   1
            ------------------------------------
a - b = -2     1   1   1   1   1   1   1   1   0

res = 254          1   1   1   1   1   1   1   0
ov = 1         1
```

`res` is the low 8 bits, the difference `-%` gives. For unsigned operands the overflow bit is the
borrow out of bit 7.

```zig
@subWithOverflow(@as(u8, 3), 5)
```

## Related

- [`sub_wrap`](sub_wrap.md) -- `-%`, the wrapped difference alone.
- [`sub_safe`](sub_safe.md) -- the safety-checked `-` that Legalize expands into it.
- [`add_with_overflow`](add_with_overflow.md), [`mul_with_overflow`](mul_with_overflow.md),
  [`shl_with_overflow`](shl_with_overflow.md) -- the other overflow builtins.
