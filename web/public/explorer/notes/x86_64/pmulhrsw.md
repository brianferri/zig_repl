# `pmulhrsw` -- **P**acked **Mul**tiply **H**igh With **R**ound and **S**cale, **W**ords

[PMULHRSW -- Packed Multiply High With Round and Scale](sdm/pmulhrsw.md)

## Opcodes

| Opcode           | Instruction                | CPUID | Description                                                                                  |
| ---------------- | -------------------------- | ----- | -------------------------------------------------------------------------------------------- |
| `NP 0F 38 0B /r` | `PMULHRSW mm1, mm2/m64`    | SSSE3 | Multiply 16-bit signed words, scale and round signed doublewords, pack high 16 bits to mm1.  |
| `66 0F 38 0B /r` | `PMULHRSW xmm1, xmm2/m128` | SSSE3 | Multiply 16-bit signed words, scale and round signed doublewords, pack high 16 bits to xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The MMX register form carries that note in the SDM.

The entry title gives the name up to the S; the W is the 16-bit signed words the opcode table
says it multiplies.

Per word, the entry's Operation section computes `INT32 ((DEST * SRC) >> 14) + 1` and stores bits
16 to 1 of it: the product divided by 2 to the 15th, rounded to nearest with ties upward. Read as
fractions of 32768, 16384 is 0.5. For `pmulhrsw xmm1, xmm2`, the low four words, word 0 on the
right:

```
word                       3           2           1           0
xmm1                   16384       32767      -32768           3
xmm2                   16384       32767      -32768       16384
                ------------------------------------------------
product >> 14          16384       65532       65536           3
+ 1                    16385       65533       65537           4
xmm1                    8192       32766      -32768           2
```

Word 3 is 0.5 x 0.5 = 0.25, and word 0 is 3 x 0.5 = 1.5, rounded up to 2. In word 1, bits 16 to 1
of 65537 are `8000`, so -32768 times itself gives -32768.

## Related

- [`vpmulhrsw`](vpmulhrsw.md) -- the VEX form.
- [`pmulhw`](pmulhw.md) -- stores the high 16 bits of each product.
- [`pmullw`](pmullw.md) -- stores the low 16 bits.
