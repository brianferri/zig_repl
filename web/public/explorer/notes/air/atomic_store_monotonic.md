# `atomic_store_monotonic` -- **Atomic** **Store**, **Monotonic**

> Same as `atomic_store_unordered` but with `AtomicOrder.monotonic`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L864).
The name is the builtin [`@atomicStore`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4523)
plus the ordering `.monotonic`. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L23844)
picks it for an `@atomicStore` with that ordering.

```zig
blk: { var x: u32 = 5; @atomicStore(u32, &x, 6, .monotonic); break :blk x; }
```

## Related

- [`atomic_store_unordered`](atomic_store_unordered.md) -- the weaker ordering, and the shared
  description.
- [`atomic_store_release`](atomic_store_release.md),
  [`atomic_store_seq_cst`](atomic_store_seq_cst.md) -- the stronger orderings.
