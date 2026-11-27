# `agg_field_val` -- **Agg**regate **Field** **Val**ue

> Given a byval struct or union and a field index, returns the field byval. Uses the `ty_pl` field,
> payload is `StructField`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L702).
The doc comment speaks of a struct or union; the compiler doesn't spell out `agg`, read here as
aggregate, the word [`aggregate_init`](aggregate_init.md) uses for such values.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L680)
emits it to read a field of a runtime struct, tuple or union value: `s.f`, `t[1]`, and the payload
a `switch` on a tagged union captures.

The Legalize feature
[`expand_packed_agg_field_val`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L201)
replaces it, for a field of a bitpack struct, with a [`bit_cast`](bit_cast.md) to an integer, a
[`shr`](shr.md), a [`trunc`](trunc.md) and a `bit_cast` to the field type.

```zig
blk: { const s: struct { a: u8, b: u16 } = .{ .a = 1, .b = 2 }; break :blk s.b; }
```

## Related

- [`struct_field_ptr`](struct_field_ptr.md) -- the pointer to a field, for writing.
- [`array_elem_val`](array_elem_val.md) -- reads an element of an array value.
- [`aggregate_init`](aggregate_init.md) -- builds a struct value from its fields.
