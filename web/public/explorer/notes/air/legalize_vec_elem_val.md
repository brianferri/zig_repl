# `legalize_vec_elem_val` -- **Legalize**: **Vec**tor **Elem**ent **Val**ue

> Given a vector value and a runtime-known index, return the element value at that index. This
> instruction is similar to `array_elem_val`; the only difference is that the index here is
> runtime-known, which is usually not allowed for vectors. `Legalize` may emit this instruction
> when scalarizing vector operations. Uses the `bin_op` field. `lhs` is the vector value. `rhs` is
> the element index. Result type is the vector element type.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L1021).
The name is the pass that emits it, `Legalize`, then the operation, the value of a vector element,
as in [`array_elem_val`](array_elem_val.md). Sema never emits it.

Legalize
[emits it](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L1153)
when it scalarizes a vector operation: inside a loop over the elements, it reads each operand's
element at the loop's runtime index.

## Related

- [`legalize_vec_store_elem`](legalize_vec_store_elem.md) -- stores the computed element back.
- [`array_elem_val`](array_elem_val.md) -- the same with a comptime-known index.
