# `call_never_inline` -- **Call**, **Never** **Inline**

> Same as `call` except with the `never_inline` attribute.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L386).
It is `call` with the [`.never_inline`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/lang.zig#L1022)
modifier of [`@call`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4678),
which "Guarantees that the call will not be inlined. If the call is otherwise required to be
inlined, a compile error is emitted instead."

[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L7049)
emits it for `@call(.never_inline, ...)`.

## Related

- [`call`](call.md) -- a call with the default modifier.
- [`call_never_tail`](call_never_tail.md) -- forbids tail call optimization.
- [`dbg_inline_block`](dbg_inline_block.md) -- the block an inlined call becomes.
