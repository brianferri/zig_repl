# `spirv_runtime_array_len` -- **SPIR**-**V** **Runtime** **Array** **Len**gth

> Implements `.len` field for `@SpirvType(.{ .runtime_array = T })`. Result type is always `u32`.
> Uses the `ty_pl` field, payload is `StructField`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L985).
The doc comment gives the words: the `.len` of a SPIR-V runtime array, the type [`@SpirvType`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5977)
makes with `.runtime_array`. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L26569)
emits it for `.len` on such an array.

The langref describes the type as "An array whose length is determined at runtime", which "may
only appear as the last field of an extern struct". The payload names the struct and the field index
of the array, and Sema fails with a compile error when it can't trace the array back
to a struct field.

## Related

- [`slice_len`](slice_len.md) -- the length of a slice.
- [`struct_field_ptr`](struct_field_ptr.md) -- the field access Sema traces the array through.
