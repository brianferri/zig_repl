# `trap` -- **Trap**

> Lowers to a trap/jam instruction causing program abortion. This may lower to an instruction
> known to be invalid. Sometimes, for the lack of a better instruction, `trap` and `breakpoint` may
> compile down to the same code. Result type is always noreturn; no instructions in a block follow
> this one.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L362).
It is named after the builtin [`@trap`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5875),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L5091)
analyzes into this one.

Execution doesn't continue after it. `@trap` at compile time is the error "encountered @trap at
comptime". Sema also emits `trap` in place of a call to the panic handler when the backend doesn't
support one: for
[`@panic`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L5064)
and for
[failed safety checks](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L26210).
In a naked function with runtime safety on, the implicit return at the end of the body becomes a
[`trap`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L18086).

## Related

- [`breakpoint`](breakpoint.md) -- `@breakpoint`, after which execution may resume.
- [`unreach`](unreach.md) -- marks code that is never reached.
