# `dbg_var_ptr` -- **D**e**b**u**g** **Var**iable through a **P**oin**t**e**r**

> Marks the beginning of a local variable. The operand is a pointer pointing to the storage for the
> variable. The local may be a const or a var. Result type is always void. Uses `pl_op`. The
> payload index is the variable name. It points to the extra array, reinterpreting the bytes there
> as a null-terminated string.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L555).
The doc comment gives the words: a local variable, marked through the pointer to its storage, with
the `dbg` prefix of the debug instructions.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L5848)
analyzes the ZIR instruction of the same name into it.

AstGen emits that ZIR instruction for a [local variable](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1037)
that lives in memory: every `var`, and a `const` that has an `align` or whose initializer needs a
result location in memory. When the pointer is comptime-known, Sema emits a
[`dbg_var_val`](dbg_var_val.md) with the value for a `const`, and nothing at all for a `comptime
var`. Like the other debug instructions, it appears only in runtime code of a module that keeps
debug information.

## Related

- [`dbg_var_val`](dbg_var_val.md) -- marks a local by its value.
- [`alloc`](alloc.md) -- reserves the storage the operand points to.
- [`dbg_stmt`](dbg_stmt.md) -- marks the start of a statement.
