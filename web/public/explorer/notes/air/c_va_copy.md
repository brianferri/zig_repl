# `c_va_copy` -- **C** **Va**riadic List **Copy**

> Implements @cVaCopy builtin. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L974).
The name is the builtin's, [`@cVaCopy`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4829),
which "Implements the C macro `va_copy`"; [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L21154)
turns it into this one. The compiler doesn't spell out `va`; the reading here follows the langref's
section [C Variadic Functions](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L7038)
and the type `std.lang.VaList`.

The operand is a pointer to a `std.lang.VaList` and the result is a new `VaList` value.

## Related

- [`c_va_start`](c_va_start.md) -- creates a list.
- [`c_va_arg`](c_va_arg.md) -- reads the next argument from a list.
- [`c_va_end`](c_va_end.md) -- ends a list.
