# `pcmpeqw` -- **P**acked **C**o**mp**are for **Eq**ual of **W**ords

[PCMPEQB/PCMPEQW/PCMPEQD -- Compare Packed Data for Equal](sdm/pcmpeqb.md)

## Opcodes

| Opcode        | Instruction               | CPUID | Description                                              |
| ------------- | ------------------------- | ----- | -------------------------------------------------------- |
| `NP 0F 75 /r` | `PCMPEQW mm, mm/m64`      | MMX   | Compare packed words in mm/m64 and mm for equality.      |
| `66 0F 75 /r` | `PCMPEQW xmm1, xmm2/m128` | SSE2  | Compare packed words in xmm2/m128 and xmm1 for equality. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Compare packed words for equal" (Section 5.4.4).

For `pcmpeqw mm0, mm1`, word 0 on the right:

```
word                 3       2       1       0
mm0                 -1    1000       7       0
mm1                  1    1000       7       0
          ------------------------------------
mm0              0000H   FFFFH   FFFFH   FFFFH
```

Each equal word becomes FFFFH and each different one 0000H.

## Related

- [`vpcmpeqw`](vpcmpeqw.md) -- the VEX and EVEX forms.
- [`pcmpeqb`](pcmpeqb.md), [`pcmpeqd`](pcmpeqd.md), [`pcmpeqq`](pcmpeqq.md) -- compare bytes,
  doublewords, quadwords.
- [`pcmpgtw`](pcmpgtw.md) -- compares signed words for greater than.
