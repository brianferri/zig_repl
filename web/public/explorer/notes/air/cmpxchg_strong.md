# `cmpxchg_strong` -- **C**o**mp**are and E**xch**an**g**e, **Strong**

> Uses the `ty_pl` field with payload `Cmpxchg`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L854).
The comment gives only the data layout. The name is the builtin's, [`@cmpxchgStrong`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4711),
which the langref describes as "a strong atomic compare-and-exchange operation"; [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L23201)
turns it into this one when it can't complete it at compile time.

When the pointed-to value equals the expected one, the new value is stored and the result is
`null`; otherwise the result is the value found. Strong means a matching value always gets
exchanged. Here the expected value doesn't match, so the result is the current value, and the
variable stays the same:

```zig
blk: { var x: u32 = 5; break :blk .{ @cmpxchgStrong(u32, &x, 4, 9, .seq_cst, .seq_cst), x }; }
```

## Related

- [`cmpxchg_weak`](cmpxchg_weak.md) -- the same, allowed to fail spuriously.
- [`atomic_rmw`](atomic_rmw.md) -- an atomic read-modify-write with a fixed operation.
