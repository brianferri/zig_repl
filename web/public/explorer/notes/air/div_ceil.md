# `div_ceil` -- **Div**ision, **Ceil**ing

> Ceiling integer or float division. For integers, wrapping is illegal behavior. Both operands are
> guaranteed to be the same type, and the result type is the same as both operands. Uses the
> `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L150).
The langref calls [`@divCeil`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4892)
ceiled division. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14326)
analyzes the ZIR instruction `div_ceil` it produces into this one.

The quotient rounds toward positive infinity. With runtime safety on, Sema puts checks for an
integer divisor of zero and for the signed overflow of the minimum value divided by -1 ahead of
it.

For -7 and 7 divided by 2, each `*` marks the exact quotient, -3.5 or 3.5, and the arrow goes to
the integer `@divCeil` returns:

```
                      -4    -3    -2    -1     0     1     2     3     4
                     --+-----+-----+-----+-----+-----+-----+-----+-----+--
@divCeil(-7, 2) = -3      *-->
@divCeil(7, 2) = 4                                                  *-->
```

Both arrows point right. For -3.5 that is toward zero, as `@divTrunc` goes; for 3.5 it is away
from zero, to 4.

A backend that enables Legalize's
[`expand_div_ceil`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L186)
receives a `block` in its place: for floats a `div_float` followed by `ceil`; for integers a
`div_trunc` and a `rem`, adding one to the quotient when the remainder is nonzero (and, for signed
operands, the operands have the same sign). The
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L74)
enables it.

```zig
@divCeil(@as(i32, -7), 2)
```

## Related

- [`div_ceil_optimized`](div_ceil_optimized.md) -- `@divCeil` on floats under
  `@setFloatMode(.optimized)`.
- [`div_trunc`](div_trunc.md), [`div_floor`](div_floor.md), [`div_exact`](div_exact.md) -- the
  other rounding of division.
- [`ceil`](ceil.md) -- `@ceil`, rounding a float up.
