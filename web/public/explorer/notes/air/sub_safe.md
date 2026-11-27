# `sub_safe` -- **Sub**traction, **Safe**ty-checked

> Integer subtraction. Wrapping is a safety panic. Both operands are guaranteed to be the same
> type, and the result type is the same as both operands. The panic handler function must be
> populated before lowering AIR that contains this instruction. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L82).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `-` Subtraction; the compiler doesn't spell out `safe`, which marks the variant whose wrapping
is a safety panic.

[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L15229)
emits it for an integer `-`, and for integer negation `-x`, when runtime safety is on for the
scope: in Debug and ReleaseSafe builds, or under
[`@setRuntimeSafety(true)`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5531).

A backend that enables Legalize's
[`expand_sub_safe`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L178)
receives a `block` in its place: a `sub_with_overflow`, then a `cond_br` on its overflow bit
whose one branch panics with `integer_overflow` and whose other leaves the block with the wrapped
difference through `br`. The
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L71)
enables it.

## Related

- [`sub`](sub.md) -- `-` with runtime safety off.
- [`sub_with_overflow`](sub_with_overflow.md) -- the overflow check Legalize expands it into.
- [`add_safe`](add_safe.md), [`mul_safe`](mul_safe.md) -- the other safety-checked arithmetic.
