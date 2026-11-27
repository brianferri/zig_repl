# `dbg_inline_block` -- **D**e**b**u**g** **Inline** **Block**

> A block that represents an inlined function call. Uses the `ty_pl` field. Payload is
> `DbgInlineBlock`. See `unwrapBlock` for a way to load this tag's data.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L549).
The name is a [`block`](block.md) for an inlined call, with the `dbg` prefix of the debug
instructions. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L7259)
creates it when it inlines a call, to an [`inline fn`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3018)
for example.

The payload names the inlined function, and the body is the callee's body, analyzed at the call
site; a `return` in it becomes a [`br`](br.md) out of this block. Sema emits a plain `block`
for an inlined call in comptime code, in `@TypeOf`, and in a module that drops debug information.
Inside the block, a [`dbg_arg_inline`](dbg_arg_inline.md) marks each parameter.

## Related

- [`block`](block.md) -- the plain block Sema emits when it drops the debug information.
- [`call`](call.md) -- the call it stands in for.
- [`dbg_arg_inline`](dbg_arg_inline.md) -- the inlined call's arguments.
