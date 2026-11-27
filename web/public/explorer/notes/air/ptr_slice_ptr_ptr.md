# `ptr_slice_ptr_ptr` -- **P**oin**t**e**r** to **Slice**, **P**oin**t**e**r** **P**oin**t**e**r**

> Given a pointer to a slice, return a pointer to the pointer of the slice. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L725).
The doc comment gives the words: from a pointer to a slice, a pointer to its pointer.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L26684)
emits it when it needs the address of a runtime slice's `ptr` field, as an assignment to `s.ptr`
does.

A write through the result moves where the slice starts:

```zig
blk: { var a = [_]u8{ 1, 2, 3 }; var s: []u8 = &a; s.ptr += 1; break :blk s.ptr[0]; }
```

## Related

- [`ptr_slice_len_ptr`](ptr_slice_len_ptr.md) -- the same for the slice's length.
- [`slice_ptr`](slice_ptr.md) -- reads the pointer of a slice value.
- [`struct_field_ptr`](struct_field_ptr.md) -- the same for a struct field.
