# `struct_field_ptr_index_0` -- **Struct** **Field** **P**oin**t**e**r**, **Index** **0**

> Given a pointer to a struct or union, returns a pointer to the field. The field index is the
> number at the end of the name. Uses `ty_op` field. TODO rename to `agg_field_ptr_index_X`

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L696).
The comment covers `struct_field_ptr_index_0` through `struct_field_ptr_index_3`. The name is
[`struct_field_ptr`](struct_field_ptr.md) with the field index, 0, written into it.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L647)
picks it for a pointer to field 0, the first field declared.

With the index in the tag, the instruction's data is a `ty_op`: the result type and the pointer.
[`struct_field_ptr`](struct_field_ptr.md) stores the index in an extra payload.

```zig
blk: { var s: struct { a: u8, b: u16 } = .{ .a = 1, .b = 2 }; s.a = 50; break :blk s; }
```

## Related

- [`struct_field_ptr_index_1`](struct_field_ptr_index_1.md) -- the same for field 1.
- [`struct_field_ptr`](struct_field_ptr.md) -- the same for any field index.
- [`agg_field_val`](agg_field_val.md) -- reads a field from a struct value.
