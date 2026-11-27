# `max` -- **Max**imum

> Given two operands which can be floats, integers, or vectors, returns the greater of the
> operands. For vectors it operates element-wise. Both operands are guaranteed to be the same
> type, and the result type is the same as both operands. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L201).
The langref describes [`@max`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5238)
as returning "the biggest value included (the maximum)", and [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L1342)
analyzes the ZIR instruction `max` it produces into this one.

`@max` takes two or more arguments. Sema folds the comptime-known ones into one value and chains
the runtime-known ones through
[one `max` per extra operand](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L24534).
With floats, the langref has it return the biggest non-NaN value, and NaN only when every
operand is NaN.

```zig
@max(@as(i32, -3), 5, 2)
```

## Related

- [`min`](min.md) -- `@min`, the lesser of the operands.
- [`cmp_gt`](cmp_gt.md) -- `>`, which compares two values.
