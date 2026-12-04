# `atomic_rmw` -- **Atomic** **R**ead-**M**odify-**W**rite

> Atomically read-modify-write via a pointer. Result type is the element type of the pointer. Uses
> the `pl_op` field with payload `AtomicRmw`. Operand is `ptr`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L872).
The doc comment spells the name out. It is the builtin [`@atomicRmw`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4508),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L23807)
turns into this one for a runtime pointer; LLVM's
[`atomicrmw`](https://releases.llvm.org/23.1.0/docs/LangRef.html#i-atomicrmw) is the same operation.

The payload stores the operand and packs the operation, a `std.lang.AtomicRmwOp` such as `.Add`,
with the ordering into one flags word. The langref: it "atomically modifies the value and returns
the previous value":

```zig
blk: { var x: u32 = 5; break :blk .{ @atomicRmw(u32, &x, .Add, 3, .seq_cst), x }; }
```

## Related

- [`cmpxchg_strong`](cmpxchg_strong.md) -- an atomic update that stores only on a match.
- [`atomic_load`](atomic_load.md), [`atomic_store_seq_cst`](atomic_store_seq_cst.md) -- the
  atomic read and write.
