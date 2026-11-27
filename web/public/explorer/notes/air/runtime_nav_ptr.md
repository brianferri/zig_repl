# `runtime_nav_ptr` -- **Runtime** **Nav** **P**oin**t**e**r**

> Compute a pointer to a `Nav` at runtime, always one of: * `threadlocal var` * `extern threadlocal
> var` (or corresponding `@extern`) * `@extern` with `.is_dll_import = true` * `@extern` with
> `.relocation = .pcrel` Such pointers are runtime values, so cannot be represented with an
> InternPool index. Uses the `ty_nav` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L967).
The doc comment gives the words. `Nav` is the compiler's Named Addressable Value,
[`InternPool.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/InternPool.zig#L528)
documents it as "a global value with a name and address".
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L31149)
emits it when code takes the address of such a global.

A pointer to any other global is a comptime-known value. The four kinds the doc comment lists,
[thread local](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1025)
variables among them, get their pointer from this instruction, computed when the code runs.

## Related

- [`load`](load.md), [`store`](store.md) -- access the global through the pointer.
- [`int_from_ptr`](int_from_ptr.md) -- the pointer's address as an integer.
