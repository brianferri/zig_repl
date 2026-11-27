# `dbg_empty_stmt` -- **D**e**b**u**g** **Empty** **St**ate**m**en**t**

> Marks a statement that can be stepped to but produces no code.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L544).
The name is [`dbg_stmt`](dbg_stmt.md) with `empty` for a statement that doesn't produce any
code.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L5813)
copies the ZIR instruction of the same name into it, in runtime code of a module that keeps debug
information.

AstGen emits it at the end of the body of a
[`while`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/zig/AstGen.zig#L6637)
or a [`for`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/zig/AstGen.zig#L6969),
right after a `dbg_stmt` at the body's last token, so a debugger can step to the end of the body.

## Related

- [`dbg_stmt`](dbg_stmt.md) -- marks the start of a statement.
- [`loop`](loop.md), [`repeat`](repeat.md) -- the loop whose body it ends.
