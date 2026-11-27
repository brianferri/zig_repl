# `slice_elem_val` -- **Slice** **Elem**ent **Val**ue

> Given a slice value, and element index, return the element value at that index. Result type is
> the element type of the slice operand. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L734).
The doc comment gives the words: the value of an element of a slice.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L28001)
emits it to read `s[i]` from a runtime [slice](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L2228).

In safe builds Sema first compares the index with [`slice_len`](slice_len.md), allowing the
sentinel's index for a sentinel-terminated slice, and panics with [Index out of Bounds](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L6226)
when the check fails.

```zig
blk: { var a = [_]u8{ 1, 2, 3, 4 }; const s: []u8 = a[1..3]; break :blk .{ s.len, s[0] }; }
```

## Related

- [`slice_elem_ptr`](slice_elem_ptr.md) -- a pointer to the element, for writing.
- [`array_elem_val`](array_elem_val.md), [`ptr_elem_val`](ptr_elem_val.md) -- the same on an
  array value or through a pointer.
- [`slice_len`](slice_len.md) -- the length it is checked against.
