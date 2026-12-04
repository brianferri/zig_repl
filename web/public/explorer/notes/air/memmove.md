# `memmove` -- **Mem**ory **Move**

> Given dest pointer and source pointer, copy elements from source to dest. Dest pointer is either
> a slice or a pointer to array. The dest element type may be any type. Source pointer must have
> same element type as dest element type. Dest slice may have any alignment; source pointer may
> have any alignment. The two memory regions may overlap. Result type is always void. Uses the
> `bin_op` field. LHS is the dest slice. RHS is the source pointer. If the length is compile-time
> known (due to the destination or source being a pointer-to-array), then it is guaranteed to be
> greater than zero.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L849).
The name is the builtin's, [`@memmove`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5276),
which copies one region of memory to another, the regions possibly overlapping; [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L24860)
turns it into this one at runtime, through the same code as `@memcpy` with the overlap check left
out.

The destination ends up with what the source contained before the copy, even where the two
overlap:

```zig
blk: { var a = [_]u8{ 1, 2, 3, 4, 5 }; @memmove(a[1..], a[0..4]); break :blk a; }
```

## Related

- [`memcpy`](memcpy.md) -- the same copy for regions that don't overlap.
- [`memset`](memset.md) -- fills a region with one value.
