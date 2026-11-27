# `frame_addr` -- **Frame** **Addr**ess

> Implements @frameAddress builtin. Uses the `no_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L373).
It is named after the builtin [`@frameAddress`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5067),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L16013)
analyzes into this one.

The result is a `usize`, the base pointer of the current stack frame. Sema requires a runtime
block for it. The langref warns that the frame address may not be available in release mode
because of aggressive optimizations.

## Related

- [`ret_addr`](ret_addr.md) -- `@returnAddress`, the address the current function returns to.
