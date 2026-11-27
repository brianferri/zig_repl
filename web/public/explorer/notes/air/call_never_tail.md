# `call_never_tail` -- **Call**, **Never** **Tail**

> Same as `call` except with the `never_tail` attribute.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L384).
It is `call` with the [`.never_tail`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/lang.zig#L1019)
modifier of [`@call`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4678),
which "Prevents tail call optimization. This guarantees that the return address will point to the
callsite, as opposed to the callsite's callsite."

[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L7048)
emits it for `@call(.never_tail, ...)`. The modifier's documentation makes a call that is
otherwise required to be tail-called or inlined a compile error.

## Related

- [`call`](call.md) -- a call with the default modifier.
- [`call_always_tail`](call_always_tail.md) -- requires tail call optimization.
- [`call_never_inline`](call_never_inline.md) -- forbids inlining.
