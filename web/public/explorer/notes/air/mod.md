# `mod` -- **Mod**ulus Division

> Integer or float modulus division. Both operands are guaranteed to be the same type, and the
> result type is the same as both operands. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L173).
The langref calls [`@mod`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5336)
modulus division, and [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14710)
analyzes the ZIR instruction `mod` it produces into this one.

The result goes with floored division: `(@divFloor(a, b) * b) + @mod(a, b) == a`, so it takes the
sign of the divisor. For unsigned integers it equals `%`. With runtime safety on, Sema checks for
an integer divisor of zero ahead of it.

For 7 and -7 divided by 3 and by -3, `q` being the floored quotient:

```
 a    b   q = @divFloor(a, b)   q * b   @mod(a, b)
 7    3                     2       6            1
-7    3                    -3      -9            2
 7   -3                    -3       9           -2
-7   -3                     2      -6           -1
```

`q * b` is the multiple of `b` at or below `a` when `b` is positive, at or above it when `b` is
negative, and the result is what is left, `a - q * b`, so it has the sign of `b`.

```zig
@mod(@as(i32, -7), 3)
```

## Related

- [`mod_optimized`](mod_optimized.md) -- `@mod` on floats under `@setFloatMode(.optimized)`.
- [`rem`](rem.md) -- `@rem` and `%`, whose result takes the sign of the dividend.
- [`div_floor`](div_floor.md) -- the division this is the remainder of.
