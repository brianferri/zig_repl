# `add_with_overflow` -- **Add**ition **With** **Overflow**

> Integer addition with overflow. Both operands are guaranteed to be the same type, and the result
> is a tuple with .{res, ov}. The wrapped value is written to res and if an overflow happens, ov is
> 1. Otherwise ov is 0. Uses the `ty_pl` field. Payload is `Bin`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L212).
It is named after the builtin [`@addWithOverflow`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4453),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14989)
analyzes into this one.

When one operand is a comptime-known zero, Sema skips the instruction and builds the tuple from
the other operand and an overflow bit of 0. Legalize's `expand_add_safe` also produces it, in the
overflow check it builds for `add_safe`.

For `@addWithOverflow(@as(u8, 200), 100)`:

```
bit            8   7   6   5   4   3   2   1   0
a = 200            1   1   0   0   1   0   0   0
b = 100            0   1   1   0   0   1   0   0
            ------------------------------------
a + b = 300    1   0   0   1   0   1   1   0   0

res = 44           0   0   1   0   1   1   0   0
ov = 1         1
```

`res` is the low 8 bits, the sum `+%` gives. For unsigned operands the overflow bit is the carry
out of bit 7, the bit that doesn't fit in the type.

```zig
@addWithOverflow(@as(u8, 200), 100)
```

## Related

- [`add_wrap`](add_wrap.md) -- `+%`, the wrapped sum alone.
- [`add_safe`](add_safe.md) -- the safety-checked `+` that Legalize expands into it.
- [`sub_with_overflow`](sub_with_overflow.md), [`mul_with_overflow`](mul_with_overflow.md),
  [`shl_with_overflow`](shl_with_overflow.md) -- the other overflow builtins.
