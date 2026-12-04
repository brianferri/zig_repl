# `byte_swap` -- **Byte** **Swap**

> Reverse the bytes in an integer according to its representation in twos complement. Uses the
> `ty_op` field.

From [`Air.zig`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Air.zig#L401).
It is named after the builtin [`@byteSwap`](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/doc/langref.html.in#L4640),
which [Sema](https://codeberg.org/brianferri/zig/src/commit/b5ffcbd705c0b00bef69f771b5446e57870b8113/src/Sema.zig#L22552)
analyzes into this one.

It converts between big and little endian. The operand's bit count must be a multiple of 8; Sema
fails otherwise. A `u24` swaps its 3 bytes. In hex, byte 0 being the least significant:

```
byte                    3   2   1   0
@as(u32, 0x11223344)   11  22  33  44
@byteSwap(...)         44  33  22  11

@as(u24, 0x112233)         11  22  33
@byteSwap(...)             33  22  11
```

Each byte `i` of an `n`-byte integer lands in byte `n - 1 - i`; the bits inside a byte stay in
their order.

```zig
@byteSwap(@as(u32, 0x11223344)) == 0x44332211
```

```zig
@byteSwap(@as(u24, 0x112233)) == 0x332211
```

## Related

- [`bit_reverse`](bit_reverse.md) -- `@bitReverse`, which reverses the bits.
