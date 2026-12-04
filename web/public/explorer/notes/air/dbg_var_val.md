# `dbg_var_val` -- **D**e**b**u**g** **Var**iable by **Val**ue

> Same as `dbg_var_ptr` except the local is a const, not a var, and the operand is the local's
> value.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L558).
The name is [`dbg_var_ptr`](dbg_var_ptr.md) with `val` for the value the operand carries.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L5860)
analyzes the ZIR instruction of the same name into it.

AstGen emits that ZIR instruction for a `const` whose initializer's value serves as the local
directly, and for the captures of `if`, `while`, `for` and `switch`. Sema also emits it for a
`dbg_var_ptr` whose pointer is a comptime-known `const`, with the constant's value as the operand.
It appears only in runtime
code of a module built with debug information.

## Related

- [`dbg_var_ptr`](dbg_var_ptr.md) -- marks a local through its storage.
- [`dbg_arg_inline`](dbg_arg_inline.md) -- the same for an inlined call's argument.
