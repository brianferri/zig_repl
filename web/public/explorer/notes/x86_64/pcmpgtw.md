# `pcmpgtw` -- **P**acked **C**o**mp**are for **G**reater **T**han of Signed **W**ord Integers

[PCMPGTB/PCMPGTW/PCMPGTD -- Compare Packed Signed Integers for Greater Than](sdm/pcmpgtb.md)

## Opcodes

| Opcode        | Instruction               | CPUID | Description                                                                 |
| ------------- | ------------------------- | ----- | --------------------------------------------------------------------------- |
| `NP 0F 65 /r` | `PCMPGTW mm, mm/m64`      | MMX   | Compare packed signed word integers in mm and mm/m64 for greater than.      |
| `66 0F 65 /r` | `PCMPGTW xmm1, xmm2/m128` | SSE2  | Compare packed signed word integers in xmm1 and xmm2/m128 for greater than. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Compare packed signed word integers for greater than" (Section 5.4.4).

For `pcmpgtw mm0, mm1`, signed words, word 0 on the right:

```
word                 3       2       1       0
mm0                 -1       1     300    -300
mm1                  1      -1     300    -301
          ------------------------------------
mm0 > mm1        0000H   FFFFH   0000H   FFFFH
```

Word 3 compares -1 with 1 as signed numbers, and word 1 finds the two equal: both become 0000H.

## Related

- [`vpcmpgtw`](vpcmpgtw.md) -- the VEX and EVEX forms.
- [`pcmpgtb`](pcmpgtb.md), [`pcmpgtd`](pcmpgtd.md), [`pcmpgtq`](pcmpgtq.md) -- compare signed
  bytes, doublewords, quadwords.
- [`pcmpeqw`](pcmpeqw.md) -- compares words for equality.
