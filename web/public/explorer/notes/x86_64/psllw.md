# `psllw` -- **P**acked **S**hift **L**eft **L**ogical of **W**ords

[PSLLW/PSLLD/PSLLQ -- Shift Packed Data Left Logical](sdm/psllw.md)

## Opcodes

| Opcode           | Instruction             | CPUID | Description                                                 |
| ---------------- | ----------------------- | ----- | ----------------------------------------------------------- |
| `NP 0F F1 /r`    | `PSLLW mm, mm/m64`      | MMX   | Shift words in mm left mm/m64 while shifting in 0s.         |
| `66 0F F1 /r`    | `PSLLW xmm1, xmm2/m128` | SSE2  | Shift words in xmm1 left by xmm2/m128 while shifting in 0s. |
| `NP 0F 71 /6 ib` | `PSLLW mm1, imm8`       | MMX   | Shift words in mm left by imm8 while shifting in 0s.        |
| `66 0F 71 /6 ib` | `PSLLW xmm1, imm8`      | SSE2  | Shift words in xmm1 left by imm8 while shifting in 0s.      |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm, mm/m64` form carries that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Shift packed words left logical" (Section 5.4.6).

For `psllw mm0, 4`, words in hex, word 0 on the right:

```
word                   3       2       1       0
mm0                1234H   8001H   00FFH   F00FH
            ------------------------------------
psllw mm0, 4       2340H   0010H   0FF0H   00F0H
```

Each word shifts on its own: the top bit of 8001H leaves word 2 and doesn't carry into word 3, and
zeros come in at the bottom. A count above 15 clears every word.

## Related

- [`vpsllw`](vpsllw.md) -- the VEX and EVEX forms.
- [`pslld`](pslld.md), [`psllq`](psllq.md) -- shift doublewords, quadwords.
- [`psrlw`](psrlw.md) -- shifts right, logical.
- [`psraw`](psraw.md) -- shifts right, arithmetic.
