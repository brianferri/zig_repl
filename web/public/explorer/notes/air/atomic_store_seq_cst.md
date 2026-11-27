# `atomic_store_seq_cst` -- **Atomic** **Store**, **Seq**uentially **C**on**s**is**t**ent

> Same as `atomic_store_unordered` but with `AtomicOrder.seq_cst`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L868).
The name is the builtin [`@atomicStore`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4523)
plus the ordering `.seq_cst`. The six `AtomicOrder` values carry the names of LLVM's [atomic memory
orderings](https://releases.llvm.org/23.1.0/docs/LangRef.html#ordering), where `seq_cst` reads
"sequentially consistent" and adds a global total order on top of `acq_rel`. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L23846)
picks it for an `@atomicStore` with that ordering.

```zig
blk: { var x: u32 = 5; @atomicStore(u32, &x, 6, .seq_cst); break :blk x; }
```

## Related

- [`atomic_store_unordered`](atomic_store_unordered.md) -- the shared description.
- [`atomic_store_release`](atomic_store_release.md) -- the next weaker ordering.
- [`atomic_rmw`](atomic_rmw.md) -- an atomic read-modify-write.
