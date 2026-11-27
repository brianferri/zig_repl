# `work_group_size` -- **Work** **Group** **Size**

> Implements @workGroupSize builtin. Result type is always `u32` Uses the `pl_op` field, payload
> is the dimension to get the work group size for. Operand is unused and set to Ref.none

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L996).
The name is the builtin's, [`@workGroupSize`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L6092),
which "Returns the number of work items that a work group has in dimension `dimension`". [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L25458)
emits it on the GPU targets it accepts, `amdgcn`, `spirv32`, `spirv64`, `nvptx` and `nvptx64`, and
fails on any other.

The dimension must be comptime-known.

## Related

- [`work_item_id`](work_item_id.md) -- an index below this size.
- [`work_group_id`](work_group_id.md) -- the index of the work group itself.
