# `pslld` -- **P**acked **S**hift **L**eft **L**ogical of **D**oublewords

[PSLLW/PSLLD/PSLLQ -- Shift Packed Data Left Logical](sdm/psllw.md)

## Opcodes

| Opcode           | Instruction             | CPUID | Description                                                       |
| ---------------- | ----------------------- | ----- | ----------------------------------------------------------------- |
| `NP 0F F2 /r`    | `PSLLD mm, mm/m64`      | MMX   | Shift doublewords in mm left by mm/m64 while shifting in 0s.      |
| `66 0F F2 /r`    | `PSLLD xmm1, xmm2/m128` | SSE2  | Shift doublewords in xmm1 left by xmm2/m128 while shifting in 0s. |
| `NP 0F 72 /6 ib` | `PSLLD mm, imm8`        | MMX   | Shift doublewords in mm left by imm8 while shifting in 0s.        |
| `66 0F 72 /6 ib` | `PSLLD xmm1, imm8`      | SSE2  | Shift doublewords in xmm1 left by imm8 while shifting in 0s.      |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` forms carry that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Shift packed doublewords left logical" (Section 5.4.6).

For `pslld mm0, 4`, doublewords in hex, doubleword 0 on the right:

```
doubleword                 1           0
mm0                12345678H   80000001H
            ----------------------------
pslld mm0, 4       23456780H   00000010H
```

Each doubleword shifts on its own: the top bit of 80000001H drops out and doesn't reach
doubleword 1. A count above 31 clears both.

## Related

- [`vpslld`](vpslld.md) -- the VEX and EVEX forms.
- [`psllw`](psllw.md), [`psllq`](psllq.md) -- shift words, quadwords.
- [`psrld`](psrld.md) -- shifts right, logical.
- [`psrad`](psrad.md) -- shifts right, arithmetic.
- [`vpsllvd`](vpsllvd.md) -- shifts each doubleword by its own count.
