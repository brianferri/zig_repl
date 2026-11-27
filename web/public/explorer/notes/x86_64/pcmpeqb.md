# `pcmpeqb` -- **P**acked **C**o**mp**are for **Eq**ual of **B**ytes

[PCMPEQB/PCMPEQW/PCMPEQD -- Compare Packed Data for Equal](sdm/pcmpeqb.md)

## Opcodes

| Opcode        | Instruction               | CPUID | Description                                              |
| ------------- | ------------------------- | ----- | -------------------------------------------------------- |
| `NP 0F 74 /r` | `PCMPEQB mm, mm/m64`      | MMX   | Compare packed bytes in mm/m64 and mm for equality.      |
| `66 0F 74 /r` | `PCMPEQB xmm1, xmm2/m128` | SSE2  | Compare packed bytes in xmm2/m128 and xmm1 for equality. |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Compare packed bytes for equal" (Section 5.4.4).

For `pcmpeqb mm0, mm1`, bytes in hex, byte 0 on the right:

```
byte             7   6   5   4   3   2   1   0
mm0             08  07  06  05  04  03  02  01
mm1             00  07  00  05  00  03  00  01
          ------------------------------------
mm0             00  FF  00  FF  00  FF  00  FF
```

Each equal byte becomes FFH, all ones, and each different one 00H.

## Related

- [`vpcmpeqb`](vpcmpeqb.md) -- the VEX and EVEX forms.
- [`pcmpeqw`](pcmpeqw.md), [`pcmpeqd`](pcmpeqd.md), [`pcmpeqq`](pcmpeqq.md) -- compare words,
  doublewords, quadwords.
- [`pcmpgtb`](pcmpgtb.md) -- compares signed bytes for greater than.
