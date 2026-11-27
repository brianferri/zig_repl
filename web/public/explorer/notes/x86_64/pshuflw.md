# `pshuflw` -- **P**acked **Shuf**fle of **L**ow **W**ords

[PSHUFLW -- Shuffle Packed Low Words](sdm/pshuflw.md)

## Opcodes

| Opcode           | Instruction                     | CPUID | Description                                                                                    |
| ---------------- | ------------------------------- | ----- | ---------------------------------------------------------------------------------------------- |
| `F2 0F 70 /r ib` | `PSHUFLW xmm1, xmm2/m128, imm8` | SSE2  | Shuffle the low words in xmm2/m128 based on the encoding in imm8 and store the result in xmm1. |

The name reads the SDM's title, "Shuffle Packed Low Words", with "packed" first, where the
mnemonic puts its `p`.

For `pshuflw xmm1, xmm2, 0xe1`, word 0 on the right, each two-bit field of imm8 (binary
11 10 00 01) picks one of words 0 to 3 of `xmm2`:

```
word             7     6     5     4     3     2     1     0
xmm2            a7    a6    a5    a4    a3    a2    a1    a0
imm8                                    11    10    00    01
            ------------------------------------------------
xmm1            a7    a6    a5    a4    a3    a2    a0    a1
```

This immediate swaps words 0 and 1, and the high quadword is copied as it is.

## Related

- [`vpshuflw`](vpshuflw.md) -- the VEX and EVEX forms.
- [`pshufhw`](pshufhw.md) -- shuffles the high words.
- [`pshufd`](pshufd.md) -- shuffles doublewords.
