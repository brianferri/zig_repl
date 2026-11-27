# `breakpoint` -- **Breakpoint**

> Lowers to a trap instruction causing debuggers to break here, or the next best thing. The
> debugger or something else may allow the program to resume after this point. Sometimes, for the
> lack of a better instruction, `trap` and `breakpoint` may compile down to the same code. Result
> type is always void.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L367).
It is named after the builtin [`@breakpoint`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4616),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L5099)
analyzes into this one.

Unlike `trap`, its result type is `void`, so the code after it stays reachable. `@breakpoint` at
compile time is the error "encountered @breakpoint at comptime".

## Related

- [`trap`](trap.md) -- `@trap`, after which execution doesn't continue.
