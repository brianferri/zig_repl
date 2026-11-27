# `wasm_memory_grow` -- **W**eb**As**se**m**bly **Memory** **Grow**

> Implements @wasmMemoryGrow builtin. Result type is always `isize`, Uses the `pl_op` field,
> payload represents the index of the target memory.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L926).
The name is the builtin's,
[`@wasmMemoryGrow`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5318).
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L25134)
emits it, and on other architectures fails with "builtin @wasmMemoryGrow is available when
targeting WebAssembly", which spells out `wasm`.

The operand is the number of pages to add, coerced to `usize`; the payload is the memory's index,
which must be comptime-known. The langref: "On success, returns previous memory size; on failure,
if the allocation fails, returns -1."

## Related

- [`wasm_memory_size`](wasm_memory_size.md) -- reads the same memory's size.
