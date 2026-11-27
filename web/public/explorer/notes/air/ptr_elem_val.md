# `ptr_elem_val` -- **P**oin**t**e**r** **Elem**ent **Val**ue

> Given a pointer value, and element index, return the element value at that index. The pointer
> size is either `.c` or `.many`. Result type is the element type of the pointer operand. Uses the
> `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L743).
The doc comment gives the words: the value of an element through a pointer.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L27542)
emits it to read `p[i]` from a runtime many-item pointer `[*]T` or C pointer `[*c]T`.

A many-item pointer doesn't know its length, so Sema doesn't add a bounds check. The Legalize
feature
[`expand_ptr_elem_val`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L216)
replaces it with a [`ptr_elem_ptr`](ptr_elem_ptr.md) followed by a [`load`](load.md).

```zig
blk: { const a = [_]u8{ 1, 2, 3 }; const p: [*]const u8 = &a; break :blk p[2]; }
```

## Related

- [`ptr_elem_ptr`](ptr_elem_ptr.md) -- a pointer to the element.
- [`slice_elem_val`](slice_elem_val.md), [`array_elem_val`](array_elem_val.md) -- the same on a
  slice or an array value.
- [`ptr_add`](ptr_add.md) -- advances a pointer by a number of elements.
