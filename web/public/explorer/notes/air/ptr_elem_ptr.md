# `ptr_elem_ptr` -- **P**oin**t**e**r** **Elem**ent **P**oin**t**e**r**

> Given a pointer value, and element index, return the element pointer at that index. Result type
> is pointer to the element type of the pointer operand. Uses the `ty_pl` field with payload `Bin`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L747).
The doc comment gives the words: from a pointer, the pointer to an element.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L27924)
emits it for `&a[i]` and `a[i] = v` when `a` is reached through a pointer to an array, which is
how a `var` array is indexed, and for the same on a many-item pointer
([Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L27474)).

For an array with a runtime index, safe builds first check the index against the array's length.
Legalize also emits it, when it expands a [`slice_elem_ptr`](slice_elem_ptr.md) or a
[`ptr_elem_val`](ptr_elem_val.md).

For the example below as the body of a runtime function, the explorer shows `p[1] = 7` as a
`ptr_elem_ptr` and a `store`. Index 0 on the right:

```
index         2     1     0
a before      3     2     1
a after       3     7     1
                    ^ %12 = ptr_elem_ptr(*u8, %11!, @.one_usize)
```

`%11` is `p`; the result points at `a[1]`, and the `store` of 7 through it changes that element
alone.

```zig
blk: { var a = [_]u8{ 1, 2, 3 }; const p = &a; p[1] = 7; break :blk a; }
```

## Related

- [`ptr_elem_val`](ptr_elem_val.md) -- reads the element.
- [`slice_elem_ptr`](slice_elem_ptr.md) -- the same through a slice.
- [`ptr_add`](ptr_add.md) -- adds an offset to a many-item pointer.
- [`store`](store.md) -- writes through the result.
