# `pmaddwd` -- **P**acked **M**ultiply and **Add** of **W**ord Integers into **D**oublewords

[PMADDWD -- Multiply and Add Packed Integers](sdm/pmaddwd.md)

## Opcodes

| Opcode        | Instruction               | CPUID | Description                                                                                                                             |
| ------------- | ------------------------- | ----- | --------------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F F5 /r` | `PMADDWD mm, mm/m64`      | MMX   | Multiply the packed words in mm by the packed words in mm/m64, add adjacent doubleword results, and store in mm.                        |
| `66 0F F5 /r` | `PMADDWD xmm1, xmm2/m128` | SSE2  | Multiply the packed word integers in xmm1 by the packed word integers in xmm2/m128, add adjacent doubleword results, and store in xmm1. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Multiply and add packed word integers" (Section 5.4.3); the D reads the doubleword results the
opcode table names.

For `pmaddwd mm0, mm1`, signed words, lane 0 on the right:

```
word                   3         2         1         0
mm0                  300        -2      1000      1000
mm1                  300         7      1000      1000
product            90000       -14   1000000   1000000
          --------------------------------------------
doubleword                       1                   0
mm0                          89986             2000000
```

Each product takes 32 bits, and adjacent pairs add: 90000 - 14 = 89986 and 1000000 + 1000000
= 2000000.

## Related

- [`vpmaddwd`](vpmaddwd.md) -- the VEX and EVEX forms.
- [`pmaddubsw`](pmaddubsw.md) -- multiplies unsigned by signed bytes and adds adjacent words.
- [`pmullw`](pmullw.md), [`pmulhw`](pmulhw.md) -- multiply words and return the low or high half.
