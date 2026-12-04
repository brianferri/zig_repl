# `int_cast` -- **Int**eger **Cast**

> Returns an integer with a different type than the operand. The new type may have fewer, the
> same, or more bits than the operand type. The new type may also differ in signedness from the
> operand type. However, the instruction guarantees that the same integer value fits in both types.
> The new type may also be an enum type, in which case the integer cast operates on the integer tag
> type of the enum. See `trunc` for integer truncation. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L644).
The name is the builtin's, [`@intCast`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5164),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L9371)
turns into this one when runtime safety is off; with safety on it emits
[`int_cast_safe`](int_cast_safe.md).

Sema also emits it for the
[integer widening](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L3567)
coercion
([Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L28633)),
where the value always fits, and for `@enumFromInt` with safety off. For 200 cast from `u32` to
`u8`, in hex, byte 0 being the least significant:

```
byte                      3   2   1   0
@as(u32, 200)            00  00  00  c8
                        [ dropped  ]
@as(u8, @intCast(...))               c8
```

The bytes that don't fit in the `u8` are all zero, so the value fits. The value itself stays the
same; only its type changes:

```zig
@as(u8, @intCast(@as(u32, 200)))
```

## Related

- [`int_cast_safe`](int_cast_safe.md) -- the same, checking that the value fits.
- [`trunc`](trunc.md) -- takes the low bits of a value that doesn't fit.
- [`fpext`](fpext.md) -- the float widening coercion.
