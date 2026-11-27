# `slice_ptr` -- **Slice** **P**oin**t**e**r**

> Given a slice value, return the pointer. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L719).
The doc comment gives the words: the pointer of a [slice](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L2228),
`ptr` as the field is named. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L31368)
emits it for `s.ptr` on a runtime slice.

The result is a many-item pointer to the first element. Sema also emits it where it needs the
pointer itself: slicing a slice, coercing a slice to a pointer, and `@memcpy` and `@memmove` on
slices.

```zig
blk: { var a = [_]u8{ 1, 2, 3 }; const s: []u8 = &a; break :blk s.ptr[2]; }
```

## Related

- [`slice_len`](slice_len.md) -- the other half of a slice.
- [`ptr_slice_ptr_ptr`](ptr_slice_ptr_ptr.md) -- a pointer to the pointer, for writing it.
- [`ptr_elem_val`](ptr_elem_val.md) -- indexes the many-item pointer it returns.
