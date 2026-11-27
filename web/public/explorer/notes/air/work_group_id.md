# `work_group_id` -- **Work** **Group** **Id**entifier

> Implements @workGroupId builtin. Result type is always `u32` Uses the `pl_op` field, payload is
> the dimension to get the work group id for. Operand is unused and set to Ref.none

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L1001).
The name is the builtin's, [`@workGroupId`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L6085),
which "Returns the index of the work group in the current kernel invocation"; the compiler doesn't
spell out `id`, read here as identifier. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L25459)
emits it on the GPU targets it accepts, `amdgcn`, `spirv32`, `spirv64`, `nvptx` and `nvptx64`, and
fails on any other.

The dimension must be comptime-known.

## Related

- [`work_item_id`](work_item_id.md) -- the index of a work item within its group.
- [`work_group_size`](work_group_size.md) -- the number of work items in a group.
