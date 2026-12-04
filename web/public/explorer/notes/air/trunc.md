# `trunc` -- **Trunc**ate

> Truncate higher bits from an integer, resulting in an integer type with the same sign but an
> equal or smaller number of bits. Uses the `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L654).
The name is the doc comment's verb, also the name of LLVM's
[`trunc`](https://releases.llvm.org/23.1.0/docs/LangRef.html#i-trunc) instruction and of the builtin [`@truncate`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L5888),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L22475)
turns into this one for a runtime operand.

The result is the low bits of the value. A `@truncate` to a type at least as wide coerces. For
300 truncated from `u32` to `u8`, in hex, byte 0 being the least significant:

```
byte                       3   2   1   0
@as(u32, 300)             00  00  01  2c
                         [ dropped  ]
@as(u8, @truncate(...))               2c
```

The dropped byte 1 contains a 1, so the value changes: 300 mod 256 = 44, which is 0x2c.

```zig
@as(u8, @truncate(@as(u32, 300)))
```

## Related

- [`int_cast`](int_cast.md) -- converts a value that fits.
- [`fptrunc`](fptrunc.md) -- converts a float to a smaller float type.
- [`trunc_float`](trunc_float.md) -- rounds a float toward zero.
