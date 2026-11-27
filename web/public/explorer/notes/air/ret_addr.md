# `ret_addr` -- **Ret**urn **Addr**ess

> Yields the return address of the current function. Uses the `no_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L370).
The doc comment names it: the return address. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L16001)
analyzes [`@returnAddress`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5457)
into it.

The result is a `usize`: the address of the next machine code instruction that runs when the
current function returns. If the function gets inlined into its caller, the address applies to
the caller. In a comptime scope, Sema gives 0.

## Related

- [`frame_addr`](frame_addr.md) -- `@frameAddress`, the base pointer of the current frame.
- [`ret`](ret.md) -- returns from the function.
