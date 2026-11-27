# `memset` -- **Mem**ory **Set**

> Given dest pointer and value, set all elements at dest to value. Dest pointer is either a slice
> or a pointer to array. The element type may be any type, and the slice may have any alignment.
> Result type is always void. Uses the `bin_op` field. LHS is the dest slice. RHS is the element
> value. The element value may be undefined, in which case the destination memory region has
> undefined bytes after this instruction is evaluated. In such case ignoring this instruction is
> legal lowering. If the length is compile-time known (due to the destination being a
> pointer-to-array), then it is guaranteed to be greater than zero.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L817).
The name is the builtin's, [`@memset`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5266),
which "sets all the elements of a memory region"; [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L24964)
turns it into this one at runtime when safety is off, and into [`memset_safe`](memset_safe.md) when
safety is on.

The value is coerced to the destination's element type and written to every element.

```zig
blk: { var a: [4]u8 = undefined; @memset(&a, 9); break :blk a; }
```

## Related

- [`memset_safe`](memset_safe.md) -- the same, with undefined values marked.
- [`memcpy`](memcpy.md) -- copies a region from another.
- [`splat`](splat.md) -- the same filling for a vector or array value.
