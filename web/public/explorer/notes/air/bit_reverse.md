# `bit_reverse` -- **Bit** **Reverse**

> Reverse the bits in an integer according to its representation in twos complement. Uses the
> `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L404).
It is named after the builtin [`@bitReverse`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4658),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L22565)
analyzes into this one.

The bit pattern is mirrored, the sign bit included: the most significant bit trades places with
the least significant one. For `0b1011_0110` as a `u8`:

```
bit                     7   6   5   4   3   2   1   0
a = 0b1011_0110         1   0   1   1   0   1   1   0
                     --------------------------------
@bitReverse(a) = 109    0   1   1   0   1   1   0   1
```

Each bit `i` lands in bit `7 - i`: bit 7's 1 lands in bit 0, bit 0's 0 lands in bit 7.

```zig
@bitReverse(@as(u8, 0b1011_0110))
```

## Related

- [`byte_swap`](byte_swap.md) -- `@byteSwap`, which reverses the bytes.
