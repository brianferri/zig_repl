# `reduce_optimized` -- **Reduce**, **Optimized**

> Same as `reduce` with optimized float mode.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L782).
The name is [`reduce`](reduce.md) plus `optimized`, the float mode [`@setFloatMode(.optimized)`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5503)
selects. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L756)
picks it for a reduction of a float vector in a scope with that float mode; integer and `bool`
vectors always get `reduce`.

The [`@reduce`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5657)
entry gives the difference: on floats "the operation associativity is preserved, unless the float
mode is set to `.optimized`".

## Related

- [`reduce`](reduce.md) -- the same in strict float mode.
- [`int_from_float_optimized`](int_from_float_optimized.md) -- another optimized-mode tag.
