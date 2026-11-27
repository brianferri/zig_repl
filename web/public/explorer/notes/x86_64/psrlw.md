# `psrlw` -- **P**acked **S**hift **R**ight **L**ogical of **W**ords

[PSRLW/PSRLD/PSRLQ -- Shift Packed Data Right Logical](sdm/psrlw.md)

## Opcodes

| Opcode           | Instruction             | CPUID | Description                                                                      |
| ---------------- | ----------------------- | ----- | -------------------------------------------------------------------------------- |
| `NP 0F D1 /r`    | `PSRLW mm, mm/m64`      | MMX   | Shift words in mm right by amount specified in mm/m64 while shifting in 0s.      |
| `66 0F D1 /r`    | `PSRLW xmm1, xmm2/m128` | SSE2  | Shift words in xmm1 right by amount specified in xmm2/m128 while shifting in 0s. |
| `NP 0F 71 /2 ib` | `PSRLW mm, imm8`        | MMX   | Shift words in mm right by imm8 while shifting in 0s.                            |
| `66 0F 71 /2 ib` | `PSRLW xmm1, imm8`      | SSE2  | Shift words in xmm1 right by imm8 while shifting in 0s.                          |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` forms carry that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Shift packed words right logical" (Section 5.4.6).

For `psrlw mm0, 4`, words in hex, word 0 on the right:

```
word                   3       2       1       0
mm0                1234H   8001H   00FFH   F00FH
            ------------------------------------
psrlw mm0, 4       0123H   0800H   000FH   0F00H
```

Each word shifts on its own, and zeros come in at the top, even for 8001H and F00FH, whose top bits
are set. A count above 15 clears every word.

## Related

- [`vpsrlw`](vpsrlw.md) -- the VEX and EVEX forms.
- [`psrld`](psrld.md), [`psrlq`](psrlq.md) -- shift doublewords, quadwords.
- [`psraw`](psraw.md) -- shifts right, arithmetic.
- [`psllw`](psllw.md) -- shifts left.
