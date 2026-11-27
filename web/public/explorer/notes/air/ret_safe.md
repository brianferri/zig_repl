# `ret_safe` -- **Ret**urn, **Safe**

> Same as `ret`, except if the operand is undefined, the returned value is 0xaa bytes, and any
> other safety metadata such as Valgrind integrations should be notified of this value being
> undefined.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L605).
The name is [`ret`](ret.md) plus `safe`, the suffix of the tags Sema picks when runtime safety is
on. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L18421)
emits it for `return` when the block wants safety: in Debug and ReleaseSafe builds, or wherever [`@setRuntimeSafety(true)`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5531)
turns it on.

The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L799)
gives the reason for the `0xaa` bytes: "This is to catch bugs early, and to help detect use of
undefined memory in a debugger."

## Related

- [`ret`](ret.md) -- the plain return, emitted with safety off.
- [`store_safe`](store_safe.md), [`memset_safe`](memset_safe.md) -- the same marking for memory.
