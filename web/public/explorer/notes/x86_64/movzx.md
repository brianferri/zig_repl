# `movzx` -- **Mov**e With **Z**ero-E**x**tend

[MOVZX -- Move With Zero-Extend](sdm/movzx.md)

## Opcodes

| Opcode             | Instruction        | Description                              |
| ------------------ | ------------------ | ---------------------------------------- |
| `0F B6 /r`         | `MOVZX r16, r/m8`  | Move byte to word with zero-extension.   |
| `0F B6 /r`         | `MOVZX r32, r/m8`  | Move byte to doubleword, zero-extension. |
| `REX.W + 0F B6 /r` | `MOVZX r64, r/m8`  | Move byte to quadword, zero-extension.   |
| `0F B7 /r`         | `MOVZX r32, r/m16` | Move word to doubleword, zero-extension. |
| `REX.W + 0F B7 /r` | `MOVZX r64, r/m16` | Move word to quadword, zero-extension.   |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The `r/m8` rows carry that note in the SDM.

Zero extension fills the new high bits with zeros, so an unsigned value keeps its value when it
widens, the way a `u8` coerces to a `u32`:

```zig
@as(u32, @as(u8, 0xfe)) == 0x0000_00fe
```

For `movzx eax, cl` with the example's `cl = 0xfe`:

```
byte                  3      2      1      0
cl                                      0xfe
              ------------------------------
movzx eax, cl      0x00   0x00   0x00   0xfe
```

Bytes 1 to 3 fill with zeros, whatever bit 7 of `cl` holds: `eax` is 0x000000fe, still 254.

## Related

- [`movsx`](movsx.md) -- the signed counterpart, filling with the sign bit.
- [`mov`](mov.md) -- moves at one size.
