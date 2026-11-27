# `aggregate_init` -- **Aggregate** **Init**ialization

> Constructs a vector, tuple, struct, or array value out of runtime-known elements. Some of the
> elements may be comptime-known. Uses the `ty_pl` field, payload is index of an array of elements,
> each of which is a `Ref`. Length of the array is given by the vector type. If the type is an
> array with a sentinel, the AIR elements do not include it explicitly.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L897).
The doc comment lists the aggregates it constructs; `init` abbreviates initialization, the word
the langref uses for [`@unionInit`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L6061).
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L775)
emits it to build a struct, tuple, array or vector value from runtime-known elements, as a
literal with a runtime element can.

Legalize emits it too: `expand_array_to_vector` and `expand_array_splat` produce one, and
`expand_packed_aggregate_init` replaces one that builds a bitpack struct with a sequence of
`shl_exact`, `bit_cast`, `int_cast` and `bit_or`.

```zig
.{ @as(u8, 1), true }
```

## Related

- [`agg_field_val`](agg_field_val.md) -- reads a field back out.
- [`union_init`](union_init.md) -- the same for a union.
- [`splat`](splat.md) -- builds a vector or array of one repeated value.
