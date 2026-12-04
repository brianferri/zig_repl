# `pmaddubsw` -- **P**acked **M**ultiply-**Add** **U**nsigned by Signed **B**ytes, **S**aturated **W**ords

[PMADDUBSW -- Multiply and Add Packed Signed and Unsigned Bytes](sdm/pmaddubsw.md)

## Opcodes

| Opcode           | Instruction                 | CPUID | Description                                                                                                   |
| ---------------- | --------------------------- | ----- | ------------------------------------------------------------------------------------------------------------- |
| `NP 0F 38 04 /r` | `PMADDUBSW mm1, mm2/m64`    | SSSE3 | Multiply signed and unsigned bytes, add horizontal pair of signed words, pack saturated signed-words to mm1.  |
| `66 0F 38 04 /r` | `PMADDUBSW xmm1, xmm2/m128` | SSSE3 | Multiply signed and unsigned bytes, add horizontal pair of signed words, pack saturated signed-words to xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The MMX register form carries that note in the SDM.

The entry title names the multiply and add of unsigned and signed bytes, and the opcode-table
description adds that each pair's sum is packed as a saturated signed word. The destination contains
the unsigned bytes and the source the signed ones.

For `pmaddubsw xmm1, xmm2`, the low eight bytes, byte 0 on the right, the bottom rows in words,
each word under the two bytes it comes from:

```
byte             7     6     5     4     3     2     1     0
xmm1 (u8)      255   255   200   100     3     2    10     1
xmm2 (i8)      127   127    -1     1    -4     5     7    -3
            ------------------------------------------------
sum                64770        -100          -2          67
xmm1               32767        -100          -2          67
```

Word 0 is 10 x 7 + 1 x -3 = 67. Word 3 is 255 x 127 twice, 64770, which saturates at 32767.

## Related

- [`vpmaddubsw`](vpmaddubsw.md) -- the VEX form.
- [`pmaddwd`](pmaddwd.md) -- multiplies words and adds pairs into doublewords.
