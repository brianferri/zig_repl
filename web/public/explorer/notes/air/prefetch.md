# `prefetch` -- **Prefetch**

> Communicates an intent to load memory. Result is always unused. Uses the `prefetch` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L906).
The name is the builtin's, [`@prefetch`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5390),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L25193)
turns into this one; LLVM's
[`llvm.prefetch`](https://releases.llvm.org/23.1.0/docs/LangRef.html#int-prefetch) intrinsic is the
same idea.

The data contains the pointer and the `PrefetchOptions`: read or write, the locality, and the cache.
The langref: "This function has no effect on the behavior of the program, only on the performance
characteristics", and the pointer is never dereferenced, so it may point to invalid memory.

## Related

- [`load`](load.md) -- the read it prepares for.
