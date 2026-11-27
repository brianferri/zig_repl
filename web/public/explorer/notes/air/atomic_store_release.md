# `atomic_store_release` -- **Atomic** **Store**, **Release**

> Same as `atomic_store_unordered` but with `AtomicOrder.release`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L866).
The name is the builtin [`@atomicStore`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4523)
plus the ordering `.release`. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L23845)
picks it for an `@atomicStore` with that ordering.

```zig
blk: { var x: u32 = 5; @atomicStore(u32, &x, 6, .release); break :blk x; }
```

## Related

- [`atomic_store_unordered`](atomic_store_unordered.md) -- the shared description.
- [`atomic_store_monotonic`](atomic_store_monotonic.md),
  [`atomic_store_seq_cst`](atomic_store_seq_cst.md) -- the neighboring orderings.
- [`atomic_load`](atomic_load.md) -- with `.acquire`, the read a release store synchronizes
  with, in LLVM's [orderings](https://releases.llvm.org/23.1.0/docs/LangRef.html#ordering).
