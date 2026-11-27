# `c_va_start` -- **C** **Va**riadic List **Start**

> Implements @cVaStart builtin. Uses the `ty` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L980).
The name is the builtin's, [`@cVaStart`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4843),
which "Implements the C macro `va_start`. Only valid inside a variadic function."; [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L21176)
turns it into this one. The compiler doesn't spell out `va`; the reading here follows the langref's
section [C Variadic Functions](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L7038)
and the type `std.lang.VaList`.

It takes only a type, the `std.lang.VaList` it returns.

## Related

- [`c_va_arg`](c_va_arg.md) -- reads the arguments from the list it returns.
- [`c_va_end`](c_va_end.md) -- ends the list.
- [`c_va_copy`](c_va_copy.md) -- copies the list.
