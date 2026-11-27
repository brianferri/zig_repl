# `dbg_arg_inline` -- **D**e**b**u**g** **Arg**ument, **Inline**

> Same as `dbg_var_val` except the local is an inline function argument.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L560).
The doc comment gives the words, an inline function argument, with the `dbg` prefix of the debug
instructions.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L7320)
emits one per parameter when it inlines a call, at the start of the inlined body.

The operand is the argument's value and the payload is the parameter's name. Like the other debug
instructions, it appears only in runtime code of a module that keeps debug information.

## Related

- [`dbg_inline_block`](dbg_inline_block.md) -- the inlined call it belongs to.
- [`dbg_var_val`](dbg_var_val.md) -- the same for a local constant.
- [`arg`](arg.md) -- a parameter of a function that wasn't inlined.
