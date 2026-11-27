# `mod_optimized` -- **Mod**ulus Division, **Optimized** float mode

> Same as `mod` with optimized float mode.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L175).
The langref calls [`@mod`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5336)
modulus division, and `.optimized` is the float mode [`@setFloatMode`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5503)
selects.

[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14710)
picks it for `@mod` when the operands are floats and the scope's float mode is `.optimized` (see
[`airTag`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L14535)).
In that mode a float divisor of zero is illegal behavior, and with runtime safety on, Sema checks
for it ahead of the division. Integer operands keep `mod` in either mode.

Compile-time evaluation operates in strict mode (see
[Floating Point Operations](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1123)),
so the difference shows only at runtime.

## Related

- [`mod`](mod.md) -- `@mod` in the default `.strict` float mode.
- [`rem_optimized`](rem_optimized.md) -- the remainder of floats under
  `@setFloatMode(.optimized)`.
