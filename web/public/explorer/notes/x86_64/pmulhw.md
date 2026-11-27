# `pmulhw` -- **P**acked **Mul**tiply and Store **H**igh Result of Signed **W**ord Integers

[PMULHW -- Multiply Packed Signed Integers and Store High Result](sdm/pmulhw.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                                                             |
| ------------- | ------------------------ | ----- | ----------------------------------------------------------------------------------------------------------------------- |
| `NP 0F E5 /r` | `PMULHW mm, mm/m64`      | MMX   | Multiply the packed signed word integers in mm1 register and mm2/m64, and store the high 16 bits of the results in mm1. |
| `66 0F E5 /r` | `PMULHW xmm1, xmm2/m128` | SSE2  | Multiply the packed signed word integers in xmm1 and xmm2/m128, and store the high 16 bits of the results in xmm1.      |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Multiply packed signed word integers and store high result" (Section 5.4.3).

For `pmulhw mm0, mm1`, signed words, lane 0 on the right:

```
word                    3          2          1          0
mm0                   300       -300      16384          2
mm1                   300        300          4          3
product         00015F90H  FFFEA070H  00010000H  00000006H
          ------------------------------------------------
mm0                 0001H      FFFEH      0001H      0000H
```

The products are 90000, -90000, 65536 and 6; each word receives the high 16 bits of its 32-bit
product, so -90000 gives FFFEH, -2.

## Related

- [`vpmulhw`](vpmulhw.md) -- the VEX and EVEX forms.
- [`pmulhuw`](pmulhuw.md) -- the unsigned counterpart.
- [`pmullw`](pmullw.md) -- stores the low 16 bits.
- [`pmulhrsw`](pmulhrsw.md) -- rounds and scales the high bits.
