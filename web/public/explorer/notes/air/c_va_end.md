# `c_va_end` -- **C** **Va**riadic List **End**

> Implements @cVaEnd builtin. Uses the `un_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L977).
The name is the builtin's, [`@cVaEnd`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4836),
which "Implements the C macro `va_end`"; [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L21165)
turns it into this one. The compiler doesn't spell out `va`; the reading here follows the langref's
section [C Variadic Functions](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L7038)
and the type `std.lang.VaList`.

The operand is a pointer to the `std.lang.VaList` to end; the result is `void`.

## Related

- [`c_va_start`](c_va_start.md) -- creates the list it ends.
- [`c_va_copy`](c_va_copy.md) -- copies a list, which also needs ending.
