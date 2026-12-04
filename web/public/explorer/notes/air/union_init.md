# `union_init` -- **Union** **Init**ialization

> Constructs a union from a field index and a runtime-known init value. Uses the `ty_pl` field with
> payload `UnionInit`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L901).
The name is the builtin's, [`@unionInit`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L6061),
which the langref calls "the same thing as union initialization syntax"; [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L790)
emits it to build a union value from a runtime-known field value.

The payload contains the index of the active field and the field's value; the union's tag, when it
has one, is that field's.

```zig
@unionInit(union(enum) { a: u8, b: bool }, "b", true)
```

## Related

- [`aggregate_init`](aggregate_init.md) -- the same for structs, tuples, arrays and vectors.
- [`set_union_tag`](set_union_tag.md) -- activates a field of a union in memory.
- [`get_union_tag`](get_union_tag.md) -- reads which field is active.
