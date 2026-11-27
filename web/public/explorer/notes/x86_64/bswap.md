# `bswap` -- **B**yte **Swap**

[BSWAP -- Byte Swap](sdm/bswap.md)

## Opcodes

| Opcode             | Instruction | Description                                   |
| ------------------ | ----------- | --------------------------------------------- |
| `0F C8+rd`         | `BSWAP r32` | Reverses the byte order of a 32-bit register. |
| `REX.W + 0F C8+rd` | `BSWAP r64` | Reverses the byte order of a 64-bit register. |

> See IA-32 Architecture Compatibility section below.

The `BSWAP r32` row carries that note in the SDM; the section says the instruction isn't
supported on IA-32 processors earlier than the Intel486 family.

Zig's `@byteSwap` reverses the bytes the same way:

```zig
@byteSwap(@as(u32, 0x11223344)) == 0x44332211
```

For `bswap eax` with the example's `eax = 0x11223344`:

```
byte               3     2     1     0
eax             0x11  0x22  0x33  0x44
          ----------------------------
bswap eax       0x44  0x33  0x22  0x11
```

Byte 0 trades places with byte 3, and byte 1 with byte 2: `eax` is 0x44332211.

## Related

- [`movbe`](movbe.md) -- moves data and swaps its bytes in one step.
- [`xchg`](xchg.md) -- swaps the two bytes of a 16-bit value, as the SDM suggests.
- [`rol`](rol.md), [`ror`](ror.md) -- rotate bits.
