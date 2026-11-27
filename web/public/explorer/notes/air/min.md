# `min` -- **Min**imum

> Given two operands which can be floats, integers, or vectors, returns the lesser of the
> operands. For vectors it operates element-wise. Both operands are guaranteed to be the same
> type, and the result type is the same as both operands. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L207).
The langref describes [`@min`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5293)
as returning "the smallest value included (the minimum)", and [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1343)
analyzes the ZIR instruction `min` it produces into this one.

`@min` takes two or more arguments. Sema folds the comptime-known ones into one value and chains
the runtime-known ones through
[one `min` per extra operand](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L24534).
With floats, the langref has it return the smallest non-NaN value, and NaN only when every
operand is NaN.

```zig
@min(@as(f32, 1.5), -2.0)
```

## Related

- [`max`](max.md) -- `@max`, the greater of the operands.
- [`cmp_lt`](cmp_lt.md) -- `<`, which compares two values.
