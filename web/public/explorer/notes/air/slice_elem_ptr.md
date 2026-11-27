# `slice_elem_ptr` -- **Slice** **Elem**ent **P**oin**t**e**r**

> Given a slice value and element index, return a pointer to the element value at that index.
> Result type is a pointer to the element type of the slice operand. Uses the `ty_pl` field with
> payload `Bin`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L738).
The doc comment gives the words: a pointer to an element of a slice. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L28069)
emits it for `&s[i]` and for an assignment `s[i] = v` on a runtime [slice](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L2228),
after the same bounds check as [`slice_elem_val`](slice_elem_val.md) in safe builds.

The Legalize feature
[`expand_slice_elem_ptr`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L214)
replaces it with a [`slice_ptr`](slice_ptr.md) followed by a [`ptr_elem_ptr`](ptr_elem_ptr.md).
A write through it lands in the memory the slice views:

```zig
blk: { var a = [_]u8{ 1, 2, 3 }; const s: []u8 = &a; s[0] = 9; break :blk a; }
```

## Related

- [`slice_elem_val`](slice_elem_val.md) -- reads the element.
- [`ptr_elem_ptr`](ptr_elem_ptr.md) -- the same through a pointer.
- [`store`](store.md) -- writes through the result.
