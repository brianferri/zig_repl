# `array_elem_val` -- **Array** **Elem**ent **Val**ue

> Given an (array value or vector value) and element index, return the element value at that
> index. If the lhs is a vector value, the index is guaranteed to be comptime-known. Result type is
> the element type of the array operand. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L730).
The doc comment gives the words: the value of an element of an array.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L27736)
emits it for `a[i]` on a runtime array value, and for
[`v[i]`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L27777)
on a runtime vector with a comptime-known index.

For an array with a runtime index, safe builds first check the index against the length, a failure
being [Index out of Bounds](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L6226).

```zig
@as([3]u8, .{ 1, 2, 3 })[1]
```

## Related

- [`legalize_vec_elem_val`](legalize_vec_elem_val.md) -- the same on a vector with a runtime
  index.
- [`slice_elem_val`](slice_elem_val.md), [`ptr_elem_val`](ptr_elem_val.md) -- the same through a
  slice or a pointer.
- [`agg_field_val`](agg_field_val.md) -- reads a field of a struct value.
