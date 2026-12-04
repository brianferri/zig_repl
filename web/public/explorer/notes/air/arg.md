# `arg` -- **Arg**ument

> The first N instructions in the main block must be one arg instruction per function parameter.
> This makes function parameters participate in liveness analysis without any special handling.
> Uses the `arg` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L43).
`Air.zig` shortens argument to `arg` in its tag names: it documents
[`dbg_arg_inline`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L559)
as "an inline function argument".

When analysis of a function body starts,
[`Zcu/PerThread.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Zcu/PerThread.zig#L3460)
appends one `arg` per runtime parameter, storing the parameter's type and its index among the
function's ZIR parameters. A parameter bound to a comptime argument of a generic instance, or
whose type has only one possible value, becomes that value and doesn't get an `arg`.

## Related

- [`call`](call.md) -- passes the arguments the callee reads through its `arg`s.
- [`dbg_arg_inline`](dbg_arg_inline.md) -- names an argument of an inlined call for debug info.
