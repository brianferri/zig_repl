# `dbg_stmt` -- **D**e**b**u**g** **St**ate**m**en**t**

> Notes the beginning of a source code statement and marks the line and column. Result type is
> always void. Uses the `dbg_stmt` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L542).
The ZIR instruction of the same name, which
[`Zir.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/zig/Zir.zig#L422)
documents as "Used for debug info", spells out `dbg`;
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L5803)
copies it into this one.

The line and column count from the declaration that contains the statement. Sema emits it only in
runtime code of a module built with debug information. When the previous instruction is also a
`dbg_stmt`, the earlier statement didn't produce any code, and Sema overwrites its line and column
with the new statement's.

## Related

- [`dbg_empty_stmt`](dbg_empty_stmt.md) -- a statement that doesn't produce any code.
- [`dbg_var_ptr`](dbg_var_ptr.md), [`dbg_var_val`](dbg_var_val.md) -- mark a local variable for
  the debugger.
- [`dbg_inline_block`](dbg_inline_block.md) -- the debug information of an inlined call.
