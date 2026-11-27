# `field_parent_ptr` -- **Field** **Parent** **P**oin**t**e**r**

> Implements @fieldParentPtr builtin. Uses the `ty_pl` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L915).
The name is the builtin's, [`@fieldParentPtr`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5030),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L24118)
turns into this one for a runtime field pointer.

The langref: "Given a pointer to a struct or union field, returns a pointer to the struct or union
containing that field." It is the inverse of [`struct_field_ptr`](struct_field_ptr.md), stepping
back from the field to the start of its parent.

## Related

- [`struct_field_ptr`](struct_field_ptr.md) -- the step from the parent to the field.
- [`ptr_sub`](ptr_sub.md) -- moves a pointer back by a number of elements.
