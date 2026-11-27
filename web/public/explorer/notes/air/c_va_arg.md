# `c_va_arg` -- **C** **Va**riadic **Arg**ument

> Implements @cVaArg builtin. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L971).
The name is the builtin's, [`@cVaArg`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4822),
which "Implements the C macro `va_arg`"; [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L21142)
turns it into this one. The compiler doesn't spell out `va`; the reading here follows the langref's
section [C Variadic Functions](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L7038).

The operand is a pointer to the `std.lang.VaList` and the type is the type of the argument to
read, the builtin's second parameter.

## Related

- [`c_va_start`](c_va_start.md) -- creates the list it reads from.
- [`c_va_copy`](c_va_copy.md), [`c_va_end`](c_va_end.md) -- copy and end a list.
- [`arg`](arg.md) -- a named parameter.
