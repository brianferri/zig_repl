# `inferred_alloc` -- **Inferred** **Alloc**ation

> This special instruction only exists temporarily during semantic analysis and is guaranteed to
> be unreachable in machine code backends. It tracks a set of types that have been stored to an
> inferred allocation. Uses the `inferred_alloc` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L236).
The doc comment names it: an inferred allocation.

A local whose type comes from its initializer, `var x = ...` or a `const` with a runtime
initializer, becomes the ZIR instruction `alloc_inferred` or `alloc_inferred_mut`, and in a
runtime block
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L3831)
analyzes it into this placeholder. Each store to it is recorded. At the ZIR instruction
`resolve_inferred_alloc`, Sema
[resolves the peer type of the stored values](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L3897),
rewrites the placeholder into an `alloc` of that type, and redoes the stores against it. A `const`
whose value turns out comptime-known becomes a constant pointer.

## Related

- [`alloc`](alloc.md) -- what it becomes once its type is known.
- [`inferred_alloc_comptime`](inferred_alloc_comptime.md) -- the same placeholder in a comptime
  block.
- [`store`](store.md) -- the stores it records.
