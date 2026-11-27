# `addrspace_cast` -- **Addr**ess **Space** **Cast**

> Convert the address space of a pointer. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L951).
The name is the builtin's, [`@addrSpaceCast`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4443),
which "Converts a pointer from one address space to another". [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L22248)
emits it in its shared pointer cast code when the address space changes, after any other part of the
cast.

The result type keeps the operand's pointer attributes with the new address space; an optional
pointer stays optional. The langref: "Depending on the current target and address spaces, this
cast may be a no-op, a complex operation, or illegal."

## Related

- [`ptr_cast`](ptr_cast.md) -- changes the other attributes of a pointer type.
- [`int_from_ptr`](int_from_ptr.md) -- the address as an integer.
