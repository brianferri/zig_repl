# `ptr_cast` -- **P**oin**t**e**r** **Cast**

> Cast a pointer to a different pointer type. The result type is a slice iff the operand type is a
> slice (the length of the slice does not change). All other pointer attributes except for the
> address space may change. Supports vectors of pointers. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L302).
It is named after the builtin [`@ptrCast`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5406),
which Sema analyzes through [`ptrCastFull`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L21776)
into this one.

[AstGen](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/zig/AstGen.zig#L8843)
merges nested `@ptrCast`, `@alignCast`, `@addrSpaceCast`, `@constCast` and `@volatileCast`
calls into one ZIR instruction, so the whole chain becomes one cast. A cast between slices whose
length stays the same is a single `ptr_cast`; a cast that changes a slice's length takes the
slice apart, casts its pointer, and builds a new `slice`. An address space change goes through
`addrspace_cast`. With runtime safety on, an `@alignCast` gets an alignment check ahead of it.
Sema also emits `ptr_cast` for
[coercions](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L28170)
whose strategy is a `ptr_cast`.

## Related

- [`bit_cast`](bit_cast.md) -- `@bitCast`, the cast between types of the same size.
- [`addrspace_cast`](addrspace_cast.md) -- `@addrSpaceCast`, the cast between address spaces.
- [`int_from_ptr`](int_from_ptr.md), [`ptr_from_int`](ptr_from_int.md) -- the casts between
  pointers and integers.
