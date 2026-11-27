# `pcmpeqd` -- **P**acked **C**o**mp**are for **Eq**ual of **D**oublewords

[PCMPEQB/PCMPEQW/PCMPEQD -- Compare Packed Data for Equal](sdm/pcmpeqb.md)

## Opcodes

| Opcode        | Instruction               | CPUID | Description                                                    |
| ------------- | ------------------------- | ----- | -------------------------------------------------------------- |
| `NP 0F 76 /r` | `PCMPEQD mm, mm/m64`      | MMX   | Compare packed doublewords in mm/m64 and mm for equality.      |
| `66 0F 76 /r` | `PCMPEQD xmm1, xmm2/m128` | SSE2  | Compare packed doublewords in xmm2/m128 and xmm1 for equality. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Compare packed doublewords for equal" (Section 5.4.4).

For `pcmpeqd mm0, mm1`, doubleword 0 on the right:

```
doubleword               1           0
mm0                     -1      100000
mm1                     -1      100001
          ----------------------------
mm0              FFFFFFFFH   00000000H
```

Each equal doubleword becomes FFFFFFFFH and each different one 00000000H.

## Related

- [`vpcmpeqd`](vpcmpeqd.md) -- the VEX and EVEX forms.
- [`pcmpeqb`](pcmpeqb.md), [`pcmpeqw`](pcmpeqw.md), [`pcmpeqq`](pcmpeqq.md) -- compare bytes,
  words, quadwords.
- [`pcmpgtd`](pcmpgtd.md) -- compares signed doublewords for greater than.
