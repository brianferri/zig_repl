# `cmpxchg_weak` -- **C**o**mp**are and E**xch**an**g**e, **Weak**

> Uses the `ty_pl` field with payload `Cmpxchg`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L852).
The comment gives only the data layout. The name is the builtin's, [`@cmpxchgWeak`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4733),
which the langref describes as "a weak atomic compare-and-exchange operation"; [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L23200)
turns it into this one when it can't complete it at compile time.

The payload contains the pointer, the expected value, the new value, and the success and failure
orderings. When the pointed-to value equals the expected one, the new value is stored and the
result is `null`; otherwise the result is the value found. Weak means the exchange may fail
spuriously even when the values are equal, which the langref calls fine in a retry loop. At
compile time it succeeds whenever the values match:

```zig
blk: { var x: u32 = 5; break :blk .{ @cmpxchgWeak(u32, &x, 5, 9, .seq_cst, .seq_cst), x }; }
```

## Related

- [`cmpxchg_strong`](cmpxchg_strong.md) -- the same, exchanging every matching value.
- [`atomic_rmw`](atomic_rmw.md) -- an atomic read-modify-write with a fixed operation.
- [`atomic_load`](atomic_load.md), [`atomic_store_seq_cst`](atomic_store_seq_cst.md) -- the
  atomic read and write.
