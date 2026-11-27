# `ret` -- **Ret**urn

> Return a value from a function. Result type is always noreturn; no instructions in a block follow
> this one. Uses the `un_op` field. Triggers `resolveTypeLayout` on the return type.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L600).
The doc comment spells the name out, LLVM's
[`ret`](https://releases.llvm.org/23.1.0/docs/LangRef.html#i-ret) as well.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L18421)
emits it for `return` in a function that isn't being inlined, when runtime safety is off; with
safety on it emits [`ret_safe`](ret_safe.md).

A `return` inside an inlined call becomes a [`br`](br.md) out of the call's block. Sema also emits
`ret` after a call made with `.always_tail`, returning the callee's result
([`handleTailCall`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig)).

## Related

- [`ret_safe`](ret_safe.md) -- the same, with undefined results marked.
- [`ret_load`](ret_load.md) -- returns the value a pointer points to.
- [`call`](call.md), [`call_always_tail`](call_always_tail.md) -- the calls it returns from.
