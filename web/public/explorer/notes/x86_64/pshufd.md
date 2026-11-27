# `pshufd` -- **P**acked **Shuf**fle of **D**oublewords

[PSHUFD -- Shuffle Packed Doublewords](sdm/pshufd.md)

## Opcodes

| Opcode           | Instruction                    | CPUID | Description                                                                                      |
| ---------------- | ------------------------------ | ----- | ------------------------------------------------------------------------------------------------ |
| `66 0F 70 /r ib` | `PSHUFD xmm1, xmm2/m128, imm8` | SSE2  | Shuffle the doublewords in xmm2/m128 based on the encoding in imm8 and store the result in xmm1. |

The name reads the SDM's title, "Shuffle Packed Doublewords", with "packed" first, where the
mnemonic puts its `p`.

For `pshufd xmm1, xmm2, 0x1b`, dword 0 on the right, each two-bit field of imm8 (binary
00 01 10 11) is the index of the dword of `xmm2` its result takes:

```
dword            3     2     1     0
xmm2            a3    a2    a1    a0
imm8            00    01    10    11
            ------------------------
xmm1            a0    a1    a2    a3
```

This immediate reverses the four dwords.

## Related

- [`vpshufd`](vpshufd.md) -- the VEX and EVEX forms.
- [`pshufhw`](pshufhw.md), [`pshuflw`](pshuflw.md) -- shuffle the words of one quadword.
- [`pshufw`](pshufw.md) -- shuffles the words of an MMX register.
- [`shufps`](shufps.md) -- shuffles single precision values from two sources.
