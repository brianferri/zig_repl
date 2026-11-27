# `work_item_id` -- **Work** **Item** **Id**entifier

> Implements @workItemId builtin. Result type is always `u32` Uses the `pl_op` field, payload is
> the dimension to get the work item id for. Operand is unused and set to Ref.none

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L991).
The name is the builtin's, [`@workItemId`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L6099),
which "Returns the index of the work item in the work group"; the compiler doesn't spell out `id`,
read here as identifier. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L25457)
emits it on the GPU targets it accepts, `amdgcn`, `spirv32`, `spirv64`, `nvptx` and `nvptx64`, and
fails on any other.

The dimension must be comptime-known. The langref: the result is between `0` (inclusive) and
`@workGroupSize(dimension)` (exclusive).

## Related

- [`work_group_size`](work_group_size.md) -- the bound of this index.
- [`work_group_id`](work_group_id.md) -- the index of the work group itself.
