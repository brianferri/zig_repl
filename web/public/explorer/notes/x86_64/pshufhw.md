# `pshufhw` -- **P**acked **Shuf**fle of **H**igh **W**ords

[PSHUFHW -- Shuffle Packed High Words](sdm/pshufhw.md)

## Opcodes

| Opcode           | Instruction                     | CPUID | Description                                                                                     |
| ---------------- | ------------------------------- | ----- | ----------------------------------------------------------------------------------------------- |
| `F3 0F 70 /r ib` | `PSHUFHW xmm1, xmm2/m128, imm8` | SSE2  | Shuffle the high words in xmm2/m128 based on the encoding in imm8 and store the result in xmm1. |

The name reads the SDM's title, "Shuffle Packed High Words", with "packed" first, where the
mnemonic puts its `p`.

For `pshufhw xmm1, xmm2, 0x1b`, word 0 on the right, each two-bit field of imm8 (binary
00 01 10 11) picks one of words 4 to 7 of `xmm2`, with 00 naming word 4:

```
word             7     6     5     4     3     2     1     0
xmm2            a7    a6    a5    a4    a3    a2    a1    a0
imm8            00    01    10    11
            ------------------------------------------------
xmm1            a4    a5    a6    a7    a3    a2    a1    a0
```

The high four words come out reversed, and the low quadword is copied as it is.

## Related

- [`vpshufhw`](vpshufhw.md) -- the VEX and EVEX forms.
- [`pshuflw`](pshuflw.md) -- shuffles the low words.
- [`pshufd`](pshufd.md) -- shuffles doublewords.
