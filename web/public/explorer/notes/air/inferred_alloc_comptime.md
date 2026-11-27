# `inferred_alloc_comptime` -- **Inferred** **Alloc**ation, **Comptime**

> This special instruction only exists temporarily during semantic analysis and is guaranteed to
> be unreachable in machine code backends. Used to coordinate alloc_inferred,
> store_to_inferred_ptr, and resolve_inferred_alloc instructions for comptime code. Uses the
> `inferred_alloc_comptime` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L242).
The name is `inferred_alloc` for comptime code, as the doc comment says.

[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L3820)
emits it for a local whose type comes from its initializer inside a comptime block, and for such
a `comptime var`
([`zirAllocInferredComptime`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L3739)).
Comptime code stores to it once, a value that must be comptime-known;
[`storeToInferredAllocComptime`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L4811)
records a comptime pointer to that value, and `resolve_inferred_alloc` replaces the placeholder
with the pointer.

## Related

- [`inferred_alloc`](inferred_alloc.md) -- the same placeholder in a runtime block.
- [`alloc`](alloc.md) -- the runtime allocation of a typed local.
