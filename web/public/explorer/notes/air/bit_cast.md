# `bit_cast` -- **Bit** **Cast**

> Implements `@bitCast`. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L290).
It is named after the builtin [`@bitCast`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4548),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L9470)
analyzes into this one.

The result has the same bits as the operand, read as the destination type, which is the `ty`
field. Sema emits it for more than `@bitCast`: for
[`@backingInt`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L9528),
[`@fromBackingInt`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L9606),
[`@intFromBool`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L19710),
and for
[coercions](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L28169)
whose strategy is a `bit_cast`. With runtime safety on, a runtime `@bitCast` or `@fromBackingInt`
becomes `bit_cast_safe`, whatever the destination type.

For 1.0 as an `f32`, its bits split into the fields of the IEEE-754 binary32 format the langref
gives `f32`, bit 31 on the left:

```
                           sign  exponent  mantissa
@as(f32, 1.0)                 0  01111111  00000000000000000000000
@as(u32, @bitCast(...))       0  01111111  00000000000000000000000
```

The bits don't move; read as a `u32` they are 0x3f800000, which is 1065353216.

```zig
@as(u32, @bitCast(@as(f32, 1.0)))
```

```zig
@as(i8, @bitCast(@as(u8, 255)))
```

## Related

- [`bit_cast_safe`](bit_cast_safe.md) -- checks that the result is a named value of an exhaustive
  enum.
- [`ptr_cast`](ptr_cast.md) -- `@ptrCast`, the cast between pointer types.
- [`int_from_ptr`](int_from_ptr.md), [`ptr_from_int`](ptr_from_int.md) -- the casts between
  pointers and integers.
