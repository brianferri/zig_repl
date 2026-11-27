# `call_always_tail` -- **Call**, **Always** **Tail**

> Same as `call` except with the `always_tail` attribute.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L382).
It is `call` with the [`.always_tail`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/lang.zig#L1028)
modifier of [`@call`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4678),
which "Guarantees that the call will be generated with tail call optimization. If this is not
possible, a compile error is emitted instead."

[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L7050)
emits it for `@call(.always_tail, ...)`, then
[`handleTailCall`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig)
follows it with a `ret` of its result. Sema fails the call when the backend doesn't support tail
calls on the target, or when the callee's type differs from the calling function's type.

## Related

- [`call`](call.md) -- a call with the default modifier.
- [`call_never_tail`](call_never_tail.md) -- forbids tail call optimization.
- [`ret`](ret.md) -- returns the tail call's result.
