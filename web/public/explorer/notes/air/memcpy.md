# `memcpy` -- **Mem**ory **C**o**py**

> Given dest pointer and source pointer, copy elements from source to dest. Dest pointer is either
> a slice or a pointer to array. The dest element type may be any type. Source pointer must have
> same element type as dest element type. Dest slice may have any alignment; source pointer may
> have any alignment. The two memory regions must not overlap. Result type is always void. Uses the
> `bin_op` field. LHS is the dest slice. RHS is the source pointer. If the length is compile-time
> known (due to the destination or source being a pointer-to-array), then it is guaranteed to be
> greater than zero.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L835).
The name is the builtin's, [`@memcpy`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5249),
which "copies bytes from one region of memory to another"; [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L24860)
turns it into this one at runtime. Sema also emits it to concatenate arrays with `++`.

The regions must not overlap. In safe builds Sema first checks that they don't, comparing each
region's end with the other's start, and panics when the check fails. At compile time an overlap
is an error:

```zig
blk: { var a = [_]u8{ 1, 2, 3, 4, 5 }; @memcpy(a[1..], a[0..4]); break :blk a; }
```

## Related

- [`memmove`](memmove.md) -- the same copy for regions that may overlap.
- [`memset`](memset.md) -- fills a region with one value.
- [`load`](load.md), [`store`](store.md) -- copy one value.
