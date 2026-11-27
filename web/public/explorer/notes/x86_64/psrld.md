# `psrld` -- **P**acked **S**hift **R**ight **L**ogical of **D**oublewords

[PSRLW/PSRLD/PSRLQ -- Shift Packed Data Right Logical](sdm/psrlw.md)

## Opcodes

| Opcode           | Instruction             | CPUID | Description                                                                             |
| ---------------- | ----------------------- | ----- | --------------------------------------------------------------------------------------- |
| `NP 0F D2 /r`    | `PSRLD mm, mm/m64`      | MMX   | Shift doublewords in mm right by amount specified in mm/m64 while shifting in 0s.       |
| `66 0F D2 /r`    | `PSRLD xmm1, xmm2/m128` | SSE2  | Shift doublewords in xmm1 right by amount specified in xmm2 /m128 while shifting in 0s. |
| `NP 0F 72 /2 ib` | `PSRLD mm, imm8`        | MMX   | Shift doublewords in mm right by imm8 while shifting in 0s.                             |
| `66 0F 72 /2 ib` | `PSRLD xmm1, imm8`      | SSE2  | Shift doublewords in xmm1 right by imm8 while shifting in 0s.                           |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` forms carry that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Shift packed doublewords right logical" (Section 5.4.6).

For `psrld mm0, 4`, doublewords in hex, doubleword 0 on the right:

```
doubleword                 1           0
mm0                12345678H   80000001H
            ----------------------------
psrld mm0, 4       01234567H   08000000H
```

Each doubleword shifts on its own: the 8 at the bottom of 12345678H drops out and doesn't reach
doubleword 0, and zeros come in at the top. A count above 31 clears both.

## Related

- [`vpsrld`](vpsrld.md) -- the VEX and EVEX forms.
- [`psrlw`](psrlw.md), [`psrlq`](psrlq.md) -- shift words, quadwords.
- [`psrad`](psrad.md) -- shifts right, arithmetic.
- [`pslld`](pslld.md) -- shifts left.
- [`vpsrlvd`](vpsrlvd.md) -- shifts each doubleword by its own count.
