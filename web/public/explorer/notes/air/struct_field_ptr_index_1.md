# `struct_field_ptr_index_1` -- **Struct** **Field** **P**oin**t**e**r**, **Index** **1**

> Given a pointer to a struct or union, returns a pointer to the field. The field index is the
> number at the end of the name. Uses `ty_op` field. TODO rename to `agg_field_ptr_index_X`

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L697).
The comment sits on [`struct_field_ptr_index_0`](struct_field_ptr_index_0.md) and covers this tag
too. The name is [`struct_field_ptr`](struct_field_ptr.md) with the field index, 1, written into
it.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L648)
picks it for a pointer to field 1, the second field declared.

With the index in the tag, the instruction's data is a `ty_op`: the result type and the pointer.

```zig
blk: { var s: struct { a: u8, b: u16 } = .{ .a = 1, .b = 2 }; s.b = 500; break :blk s; }
```

## Related

- [`struct_field_ptr_index_0`](struct_field_ptr_index_0.md),
  [`struct_field_ptr_index_2`](struct_field_ptr_index_2.md) -- the neighboring fields.
- [`struct_field_ptr`](struct_field_ptr.md) -- the same for any field index.
