# `shr` -- **Sh**ift **R**ight

> Shift right. `>>` The rhs type may be a scalar version of the lhs type. Uses the `bin_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L260).
The [langref](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L1145)
calls `>>` Bit Shift Right. [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L13241)
analyzes the ZIR instruction `shr` it produces into this one.

On an unsigned left operand it is a logical shift, filling with zeroes; on a signed one it is an
arithmetic shift, filling with copies of the sign bit. The shift amount has the log2 integer type
of the left operand's type, or is comptime-known. With runtime safety on, and a bit count that
isn't a power of two, Sema checks that the amount is below the bit count. `@shrExact` with safety
on also produces `shr`, followed by a check that shifting back restores the operand.

For the same 8 bits shifted right by 2, once as a `u8` and once as an `i8`:

```
bit              7   6   5   4   3   2   1   0
a = 0xf0 (u8)    1   1   1   1   0   0   0   0
a >> 2 = 60      0   0   1   1   1   1   0   0

b = -16 (i8)     1   1   1   1   0   0   0   0
b >> 2 = -4      1   1   1   1   1   1   0   0
```

Bits 1 and 0 fall off the bottom. The `u8` fills bits 7 and 6 with zeroes; the `i8` fills them
with its sign bit, 1, so the result stays negative.

```zig
@as(u8, 0xf0) >> 2
```

```zig
@as(i8, -16) >> 2
```

## Related

- [`shr_exact`](shr_exact.md) -- `@shrExact` with runtime safety off.
- [`shl`](shl.md) -- `<<`.
