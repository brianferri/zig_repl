# `pcmpgtd` -- **P**acked **C**o**mp**are for **G**reater **T**han of Signed **D**oubleword Integers

[PCMPGTB/PCMPGTW/PCMPGTD -- Compare Packed Signed Integers for Greater Than](sdm/pcmpgtb.md)

## Opcodes

| Opcode        | Instruction               | CPUID | Description                                                                       |
| ------------- | ------------------------- | ----- | --------------------------------------------------------------------------------- |
| `NP 0F 66 /r` | `PCMPGTD mm, mm/m64`      | MMX   | Compare packed signed doubleword integers in mm and mm/m64 for greater than.      |
| `66 0F 66 /r` | `PCMPGTD xmm1, xmm2/m128` | SSE2  | Compare packed signed doubleword integers in xmm1 and xmm2/m128 for greater than. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Compare packed signed doubleword integers for greater than" (Section 5.4.4).

For `pcmpgtd mm0, mm1`, signed doublewords, doubleword 0 on the right:

```
doubleword               1           0
mm0                     -1           1
mm1                      1          -1
          ----------------------------
mm0 > mm1        00000000H   FFFFFFFFH
```

-1 is FFFFFFFFH as a bit pattern, but the compare is signed, so -1 > 1 is false.

## Related

- [`vpcmpgtd`](vpcmpgtd.md) -- the VEX and EVEX forms.
- [`pcmpgtb`](pcmpgtb.md), [`pcmpgtw`](pcmpgtw.md), [`pcmpgtq`](pcmpgtq.md) -- compare signed
  bytes, words, quadwords.
- [`pcmpeqd`](pcmpeqd.md) -- compares doublewords for equality.
