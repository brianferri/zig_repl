# `legalize_vec_store_elem` -- **Legalize**: **Vec**tor **Store** **Elem**ent

> Given a pointer to a vector, a runtime-known index, and a scalar value, store the value into the
> vector at the given index. Zig does not support this operation, but `Legalize` may emit it when
> scalarizing vector operations. Uses the `pl_op` field with payload `Bin`. `operand` is the vector
> pointer. `lhs` is the element index of type `usize`. `rhs` is the element value. Result is always
> void.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L1013).
The name is the pass that emits it, `Legalize`, then the operation, a store of a vector element.
Sema never emits it; the comment above these tags in `Air.zig` says backends "can consider them
`unreachable` if they do not enable the relevant legalizations".

Legalize
[emits it](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L1254)
when it scalarizes a vector operation: a loop computes each result element and stores it into
the result vector at a runtime index. The `scalarize_*` features, the vector `bit_cast` features
and the soft-float features can produce it.

## Related

- [`legalize_vec_elem_val`](legalize_vec_elem_val.md) -- reads a vector element at a runtime
  index.
- [`store`](store.md) -- the plain store.
