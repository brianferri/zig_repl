# `ret_ptr` -- **Ret**urn Value **P**oin**t**e**r**

> If the function will pass the result by-ref, this instruction returns the result pointer.
> Otherwise it is equivalent to `alloc`. Uses the `ty` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L246).
It keeps the name of the ZIR instruction
[`ret_ptr`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/zig/Zir.zig#L619),
which "Obtains a pointer to the return value".

[AstGen](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/zig/AstGen.zig#L8034)
emits that ZIR instruction for a `return` whose operand needs a result location, and the operand
is built through the pointer; the return itself is a ZIR
[`ret_load`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/lib/std/zig/AstGen.zig#L12820)
of it.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L3082)
emits `ret_ptr` for it in a runtime function body. In a comptime block, or when the return type is
comptime-only, Sema makes a comptime allocation; inside an inlined call it emits an `alloc`.

## Related

- [`alloc`](alloc.md) -- what it is equivalent to when the result isn't passed by reference.
- [`ret_load`](ret_load.md) -- returns the value stored through this pointer.
- [`ret`](ret.md) -- returns a value.
