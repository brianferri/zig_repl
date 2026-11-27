# `ret_load` -- **Ret**urn the **Load**ed Value

> This instruction communicates that the function's result value is pointed to by the operand. If
> the function will pass the result by-ref, the operand is a `ret_ptr` instruction. Otherwise, this
> instruction is equivalent to a `load` on the operand, followed by a `ret` on the loaded value.
> Result type is always noreturn; no instructions in a block follow this one. Uses the `un_op`
> field. Triggers `resolveTypeLayout` on the return type.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L613).
The name joins [`ret`](ret.md) and [`load`](load.md), the pair the doc comment says it is
equivalent to.
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L18144)
analyzes the ZIR instruction `ret_load` into it; AstGen emits that for a `return` whose operand
was built in the function's result location.

When the function returns its result by reference, the value already sits where the caller
expects it, and the instruction only returns. In comptime code, in an inlined call and in a naked
function, Sema emits a `load` and a return of the loaded value.

## Related

- [`ret_ptr`](ret_ptr.md) -- the result pointer it usually returns through.
- [`ret`](ret.md) -- returns a value.
- [`load`](load.md) -- the read it includes.
