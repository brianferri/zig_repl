# `neg` -- **Neg**ation

> Float negation. This affects the sign of zero, inf, and NaN, which is impossible to do with sub.
> Integers are not allowed and must be represented with sub with LHS of zero. Uses the `un_op`
> field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L453).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `-a` Negation, and [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L13936)
analyzes the ZIR instruction `negate` into this one when the operand is a float.

An integer `-x` becomes `sub` from zero, and `-%x` becomes `sub_wrap` from zero. For 0.0 as an
`f32`, its bits split into the fields of the IEEE-754 binary32 format, bit 31 on the left:

```
                  sign  exponent  mantissa
@as(f32, 0.0)        0  00000000  00000000000000000000000
-@as(f32, 0.0)       1  00000000  00000000000000000000000
```

Only the sign bit changes. `0 - 0.0` would give positive zero, which is why negation is a tag of
its own. Sema negates a comptime-known float itself, and zero becomes negative zero:

```zig
-@as(f32, 0.0)
```

```zig
-@as(f64, 1.5)
```

## Related

- [`neg_optimized`](neg_optimized.md) -- float negation under `@setFloatMode(.optimized)`.
- [`sub`](sub.md), [`sub_wrap`](sub_wrap.md) -- what integer negation lowers to.
- [`abs`](abs.md) -- `@abs`.
