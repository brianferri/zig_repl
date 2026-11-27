# `ptr_slice_len_ptr` -- **P**oin**t**e**r** to **Slice**, **Len**gth **P**oin**t**e**r**

> Given a pointer to a slice, return a pointer to the length of the slice. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L722).
The doc comment gives the words: from a pointer to a slice, a pointer to its length.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L26694)
emits it when it needs the address of a runtime slice's `len` field, as an assignment to `s.len`
does.

A write through the result changes the slice's length in place:

```zig
blk: { var a = [_]u8{ 1, 2, 3 }; var s: []u8 = &a; s.len = 2; break :blk s.len; }
```

## Related

- [`ptr_slice_ptr_ptr`](ptr_slice_ptr_ptr.md) -- the same for the slice's pointer.
- [`slice_len`](slice_len.md) -- reads the length of a slice value.
- [`struct_field_ptr`](struct_field_ptr.md) -- the same for a struct field.
