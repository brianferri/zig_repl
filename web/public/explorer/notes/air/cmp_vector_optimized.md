# `cmp_vector_optimized` -- **C**o**mp**are **Vector**, **Optimized** float mode

> Same as `cmp_vector` with optimized float mode.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L492).
It is `cmp_vector` in the `.optimized` float mode [`@setFloatMode`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5503)
selects.

[`addCmpVector`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig)
picks it whenever the scope's float mode is `.optimized`, so integer vectors in such a scope get
it as well.

Compile-time evaluation operates in strict mode (see
[Floating Point Operations](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1123)),
so the difference shows only at runtime.

## Related

- [`cmp_vector`](cmp_vector.md) -- the vector comparison in the default `.strict` float mode.
- [`cmp_lt_optimized`](cmp_lt_optimized.md) -- a scalar comparison in the same mode.
