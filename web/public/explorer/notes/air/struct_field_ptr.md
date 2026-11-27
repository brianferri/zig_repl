# `struct_field_ptr` -- **Struct** **Field** **P**oin**t**e**r**

> Given a pointer to a struct or union and a field index, returns a pointer to the field. Uses the
> `ty_pl` field, payload is `StructField`. TODO rename to `agg_field_ptr`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L691).
The doc comment uses the name's words; it also covers unions, and its TODO plans the name
`agg_field_ptr`, as in [`agg_field_val`](agg_field_val.md).
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L653)
emits it to reach a field through a pointer: `s.f = v` on a `var`, `&s.f`, `p.f` for a pointer
`p`.

The four lowest field indices have their own tags,
[`struct_field_ptr_index_0`](struct_field_ptr_index_0.md) to
[`struct_field_ptr_index_3`](struct_field_ptr_index_3.md), which store the index in the tag;
`struct_field_ptr` carries any higher index in its payload. For the example below as the body of
a runtime function, the explorer shows `%1 = alloc(...)` for `s` and
`%5 = struct_field_ptr(%1, 4)` for `s.e = 5`. `@offsetOf` puts the fields at byte offsets 0 to 4;
byte 0 on the right, `?` marking the `undefined` bytes:

```
byte offset          4     3     2     1     0
field                e     d     c     b     a
after the store      5     ?     ?     ?     ?
                     ^ %5 = struct_field_ptr(%1, 4)
```

The `store` through `%5` writes field `e` alone. Here `e` is field 4:

```zig
blk: { var s: struct { a: u8, b: u8, c: u8, d: u8, e: u8 } = undefined; s.e = 5; break :blk s.e; }
```

## Related

- [`struct_field_ptr_index_0`](struct_field_ptr_index_0.md) -- the same for field 0.
- [`agg_field_val`](agg_field_val.md) -- reads a field from a struct value.
- [`field_parent_ptr`](field_parent_ptr.md) -- goes from a field pointer back to the struct.
- [`store`](store.md), [`load`](load.md) -- write and read through the result.
