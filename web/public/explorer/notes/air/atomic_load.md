# `atomic_load` -- **Atomic** **Load**

> Atomically load from a pointer. Result type is the element type of the pointer. Uses the
> `atomic_load` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L858).
The name is the builtin's, [`@atomicLoad`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4495),
which "atomically dereferences a pointer to a `T` and returns the value"; [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L23728)
turns it into this one for a runtime pointer.

The instruction's data contains the pointer and the memory ordering, a `std.lang.AtomicOrder`. At
compile time it reads the value like a plain load:

```zig
blk: { var x: u32 = 5; break :blk @atomicLoad(u32, &x, .acquire); }
```

## Related

- [`load`](load.md) -- the plain read.
- [`atomic_store_seq_cst`](atomic_store_seq_cst.md) and the other atomic stores.
- [`atomic_rmw`](atomic_rmw.md), [`cmpxchg_strong`](cmpxchg_strong.md) -- atomic updates.
