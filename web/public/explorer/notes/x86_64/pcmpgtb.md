# `pcmpgtb` -- **P**acked **C**o**mp**are for **G**reater **T**han of Signed **B**yte Integers

[PCMPGTB/PCMPGTW/PCMPGTD -- Compare Packed Signed Integers for Greater Than](sdm/pcmpgtb.md)

## Opcodes

| Opcode        | Instruction               | CPUID | Description                                                                 |
| ------------- | ------------------------- | ----- | --------------------------------------------------------------------------- |
| `NP 0F 64 /r` | `PCMPGTB mm, mm/m64`      | MMX   | Compare packed signed byte integers in mm and mm/m64 for greater than.      |
| `66 0F 64 /r` | `PCMPGTB xmm1, xmm2/m128` | SSE2  | Compare packed signed byte integers in xmm1 and xmm2/m128 for greater than. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Compare packed signed byte integers for greater than" (Section 5.4.4).

For `pcmpgtb mm0, mm1`, signed bytes, byte 0 on the right:

```
byte              7    6    5    4    3    2    1    0
mm0              -1    1  100 -100    5    5 -128  127
mm1               1   -1 -100  100    4    6  127 -128
          --------------------------------------------
mm0 > mm1       00H  FFH  FFH  00H  FFH  00H  00H  FFH
```

Byte 7 compares -1 with 1. As bit patterns they are FFH and 01H, but the compare is signed, so -1 is
the smaller and the byte becomes 00H.

## Related

- [`vpcmpgtb`](vpcmpgtb.md) -- the VEX and EVEX forms.
- [`pcmpgtw`](pcmpgtw.md), [`pcmpgtd`](pcmpgtd.md), [`pcmpgtq`](pcmpgtq.md) -- compare signed
  words, doublewords, quadwords.
- [`pcmpeqb`](pcmpeqb.md) -- compares bytes for equality.
