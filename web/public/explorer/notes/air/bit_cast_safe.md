# `bit_cast_safe` -- **Bit** **Cast**, **Safe**ty-checked

> Like `bit_cast`, but triggers a safety panic if the destination type is an exhaustive enum and
> the operand is not a valid value of this type; i.e. equivalent to a safety check based on
> `.is_named_enum_value`

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L294).
It is named after the builtin [`@bitCast`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4548);
the compiler doesn't spell out `safe`, which marks the variant with a safety panic.

With runtime safety on,
[Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L9468)
emits it for every runtime `@bitCast`, and
[for `@fromBackingInt`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L9604),
whatever the destination type; the check only matters for an exhaustive enum.

A backend that enables Legalize's
[`expand_bit_cast_safe`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L163)
receives a plain `bit_cast` in its place when the destination isn't an exhaustive enum. For an
exhaustive enum it
[receives a `block`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air/Legalize.zig#L2218):
a `bit_cast`, an `is_named_enum_value` test, and a `cond_br` that either leaves the block with the
value or panics with `invalid_enum_value`. The
[x86_64 backend](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/codegen/x86_64/CodeGen.zig#L66)
enables it.

At compile time, an integer that doesn't match a tag is an error:

```zig
@as(enum(u2) { a, b }, @fromBackingInt(@as(u2, 1)))
```

```zig
@as(enum(u2) { a, b }, @fromBackingInt(@as(u2, 3)))
```

## Related

- [`bit_cast`](bit_cast.md) -- the cast with runtime safety off.
- [`is_named_enum_value`](is_named_enum_value.md) -- the test Legalize expands the check into.
