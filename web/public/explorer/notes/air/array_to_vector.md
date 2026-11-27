# `array_to_vector` -- **Array** **to** **Vector**

> Given an array, return a vector with the same element type and length. A sentinel on the operand
> type is not included in the result. Vectors have no well-defined in-memory layout, so only the
> backend can know whether the array representation may be reinterpreted rather than copied
> element-by-element. Backends which do not lower this directly can enable
> `Air.Legalize.Feature.expand_array_to_vector`. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L760).
The doc comment uses the name's words.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L30717)
emits it when it coerces a runtime array to a vector of the same length, the coercion the langref
describes under
[Relationship with Arrays](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L2049).

The feature
[`expand_array_to_vector`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L211)
replaces it with an [`array_elem_val`](array_elem_val.md) per element followed by an
[`aggregate_init`](aggregate_init.md). Once converted, the elements take part in vector
arithmetic:

```zig
blk: { const a = [_]u8{ 1, 2, 3 }; const v: @Vector(3, u8) = a; break :blk v * v; }
```

## Related

- [`array_to_slice`](array_to_slice.md) -- the other conversion out of an array.
- [`splat`](splat.md) -- builds a vector from one scalar.
- [`aggregate_init`](aggregate_init.md) -- builds a vector from its elements.
