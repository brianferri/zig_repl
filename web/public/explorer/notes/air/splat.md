# `splat` -- **Splat**

> Given an operand, return a vector or array with all elements equal to the operand. For a
> sentinel-terminated array, the sentinel is derived from the result type. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L786).
The name is the builtin's, [`@splat`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5646),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L23331)
turns into this one for a runtime operand.

The operand is coerced to the element type first, and the result type sets the length. Legalize
can rewrite it: `expand_array_splat` turns a splat to an array into an
[`aggregate_init`](aggregate_init.md), and `splat_one_elem_to_bit_cast` turns a splat to a
one-element vector into a [`bit_cast`](bit_cast.md).

For `@splat(7)` to a `[3:0]u8`, index 0 on the right:

```
index                        3     2     1     0
@as([3:0]u8, @splat(7))      0     7     7     7
```

The 7 fills indices 0 to 2. Index 3 is the sentinel, 0, which comes from the result type.

```zig
@as([3:0]u8, @splat(7))
```

## Related

- [`reduce`](reduce.md) -- the opposite direction, every element into one scalar.
- [`aggregate_init`](aggregate_init.md) -- builds a vector from distinct elements.
- [`memset`](memset.md) -- the same filling for memory.
