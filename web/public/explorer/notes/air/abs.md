# `abs` -- **Abs**olute Value

> Absolute value of an integer, floating point number or vector. Result type is always unsigned if
> the operand is an integer. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L436).
The doc comment names it: the absolute value. It is the builtin [`@abs`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5787),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L19755)
analyzes into this one.

For a signed integer the result is the unsigned integer of the same bit width, so the absolute
value of the minimum value fits and `@abs` can't overflow. An unsigned integer operand is returned
as it is, and floats stay the same type. Sema computes a comptime-known operand itself. For the
minimum `i8`:

```
bit                     7   6   5   4   3   2   1   0
@as(i8, -128)           1   0   0   0   0   0   0   0
                     --------------------------------
@abs(...) = 128 (u8)    1   0   0   0   0   0   0   0
```

128 is past 127, the largest `i8`; it fits in the `u8` result, here in the same bits.

```zig
@abs(@as(i8, -128))
```

```zig
@TypeOf(@abs(@as(i8, -1)))
```

## Related

- [`neg`](neg.md) -- float negation.
- [`sqrt`](sqrt.md) -- another float function of one operand.
