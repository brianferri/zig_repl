# `atomic_store_unordered` -- **Atomic** **Store**, **Unordered**

> Atomically store through a pointer. Result type is always `void`. Uses the `bin_op` field. LHS is
> pointer, RHS is element.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L862).
The name is the builtin [`@atomicStore`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4523)
plus the ordering, the `AtomicOrder` value `.unordered`. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L23843)
picks the tag from the ordering argument, so the ordering lives in the tag; `.acquire` and
`.acq_rel` are compile errors for a store.

At compile time the store writes the value like a plain store:

```zig
blk: { var x: u32 = 5; @atomicStore(u32, &x, 6, .unordered); break :blk x; }
```

## Related

- [`atomic_store_monotonic`](atomic_store_monotonic.md),
  [`atomic_store_release`](atomic_store_release.md),
  [`atomic_store_seq_cst`](atomic_store_seq_cst.md) -- the stronger orderings.
- [`atomic_load`](atomic_load.md) -- the atomic read.
- [`store`](store.md) -- the plain write.
