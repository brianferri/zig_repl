# `memset_safe` -- **Mem**ory **Set**, **Safe**

> Same as `memset`, except if the element value is undefined, the memory region should be filled
> with 0xaa bytes, and any other safety metadata such as Valgrind integrations should be notified
> of this memory region being undefined.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L821).
The name is [`memset`](memset.md) plus `safe`, the suffix of the tags Sema picks when runtime safety
is on. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L24964)
emits it for a runtime [`@memset`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5266)
when the block wants safety.

The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L799)
gives the reason for the `0xaa` bytes: "This is to catch bugs early, and to help detect use of
undefined memory in a debugger." A defined value fills the region (see [`memset`](memset.md)).

## Related

- [`memset`](memset.md) -- the plain fill, emitted with safety off.
- [`store_safe`](store_safe.md), [`ret_safe`](ret_safe.md) -- the same marking for one value.
