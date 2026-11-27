# `wasm_memory_size` -- **W**eb**As**se**m**bly **Memory** **Size**

> Implements @wasmMemorySize builtin. Result type is always `usize`, Uses the `pl_op` field,
> payload represents the index of the target memory. The operand is unused and always set to
> `Ref.none`.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L921).
The name is the builtin's,
[`@wasmMemorySize`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5304).
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L25107)
emits it, and on other architectures fails with "builtin @wasmMemorySize is available when
targeting WebAssembly", which spells out `wasm`.

The result is the size of the memory with the given index, "in units of Wasm pages", each 64KB
according to the langref. The index must be comptime-known.

## Related

- [`wasm_memory_grow`](wasm_memory_grow.md) -- grows the same memory.
