# `rem` -- **Rem**ainder Division

> Integer or float remainder division. Both operands are guaranteed to be the same type, and the
> result type is the same as both operands. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L166).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `%` Remainder Division. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14777)
analyzes the ZIR instruction `rem` that [`@rem`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5442)
produces into this one.

The remainder takes the sign of the dividend, matching `div_trunc`:
`(@divTrunc(a, b) * b) + @rem(a, b) == a`.
[`%` produces it too](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14643),
when neither operand can be negative; otherwise Sema fails with "signed integers and floats must
use @rem or @mod". With runtime safety on, Sema checks for an integer divisor of zero ahead of
it.

For 7 and -7 divided by 3 and by -3, `q` being the truncated quotient:

```
 a    b   q = @divTrunc(a, b)   q * b   @rem(a, b)
 7    3                     2       6            1
-7    3                    -2      -6           -1
 7   -3                    -2       6            1
-7   -3                     2      -6           -1
```

`q * b` is the multiple of `b` nearest to `a` on the side of zero, and the remainder is what is
left, `a - q * b`, so it has the sign of `a`.

```zig
@rem(@as(i32, -7), 3)
```

```zig
@as(u32, 7) % 3
```

## Related

- [`rem_optimized`](rem_optimized.md) -- the remainder of floats under
  `@setFloatMode(.optimized)`.
- [`mod`](mod.md) -- `@mod`, whose result takes the sign of the divisor.
- [`div_trunc`](div_trunc.md) -- the division this is the remainder of.
