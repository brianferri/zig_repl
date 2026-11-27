# `call` -- **Call**

> Function call. Result type is the return type of the function being called. Uses the `pl_op`
> field with the `Call` payload. operand is the callee. Triggers `resolveTypeLayout` on the return
> type of the callee. See `unwrapCall` for a way to load this tag's data.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L380).
It keeps the name of the ZIR instruction `call`, a function call.

[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L7047)
emits it for a runtime call with call syntax, which is the `.auto` modifier of [`@call`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4678),
or with `.no_suspend`. The callee is the operand; the `Call` payload holds the argument count, and
the arguments follow it. A call that Sema inlines, to an `inline fn` or with `.always_inline`, and a
call evaluated at compile time don't become a `call`: an inlined body goes into a
`dbg_inline_block`. Sema also emits `call` for the panic handler in failed safety checks.

## Related

- [`call_always_tail`](call_always_tail.md), [`call_never_tail`](call_never_tail.md),
  [`call_never_inline`](call_never_inline.md) -- `call` with the other `@call` modifiers.
- [`arg`](arg.md) -- a parameter, as the callee receives it.
- [`ret`](ret.md) -- returns from the function called.
- [`dbg_inline_block`](dbg_inline_block.md) -- the block an inlined call becomes.
