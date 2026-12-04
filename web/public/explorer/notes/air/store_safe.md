# `store_safe` -- **Store**, **Safe**

> Same as `store`, except if the value to store is undefined, the memory region should be filled
> with 0xaa bytes, and any other safety metadata such as Valgrind integrations should be notified
> of this memory region being undefined.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L626).
The name is [`store`](store.md) plus `safe`, the suffix of the tags Sema picks when runtime safety
is on. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L30056)
emits it for an assignment through a runtime pointer when the block wants safety: in Debug and
ReleaseSafe builds, or wherever [`@setRuntimeSafety(true)`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5531)
turns it on.

The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L799)
gives the reason for the `0xaa` bytes: "This is to catch bugs early, and to help detect use of
undefined memory in a debugger." A store of an ordinary value is a plain store (see
[`store`](store.md)).

## Related

- [`store`](store.md) -- the plain store, emitted with safety off.
- [`memset_safe`](memset_safe.md), [`ret_safe`](ret_safe.md) -- the same marking for a region and
  a returned value.
