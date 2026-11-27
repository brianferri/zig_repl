# `slice_len` -- **Slice** **Len**gth

> Given a slice value, return the length. Result type is always usize. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L716).
The doc comment gives the words: the length of a [slice](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L2228),
`len` as the field is named. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L31414)
emits it for `s.len` on a runtime slice.

Sema also emits it where it needs a slice's length itself: the bounds check of `s[i]` in safe
builds, slicing a slice, and a `@ptrCast` of a slice.

```zig
blk: { var a = [_]u8{ 1, 2, 3 }; var s: []u8 = &a; s.len = 2; break :blk s.len; }
```

## Related

- [`slice_ptr`](slice_ptr.md) -- the other half of a slice.
- [`ptr_slice_len_ptr`](ptr_slice_len_ptr.md) -- a pointer to the length, for writing it.
- [`slice`](slice.md) -- builds a slice from a pointer and a length.
