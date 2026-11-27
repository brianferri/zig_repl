# `psraw` -- **P**acked **S**hift **R**ight **A**rithmetic of **W**ords

[PSRAW/PSRAD/PSRAQ -- Shift Packed Data Right Arithmetic](sdm/psraw.md)

## Opcodes

| Opcode           | Instruction             | CPUID | Description                                                         |
| ---------------- | ----------------------- | ----- | ------------------------------------------------------------------- |
| `NP 0F E1 /r`    | `PSRAW mm, mm/m64`      | MMX   | Shift words in mm right by mm/m64 while shifting in sign bits.      |
| `66 0F E1 /r`    | `PSRAW xmm1, xmm2/m128` | SSE2  | Shift words in xmm1 right by xmm2/m128 while shifting in sign bits. |
| `NP 0F 71 /4 ib` | `PSRAW mm, imm8`        | MMX   | Shift words in mm right by imm8 while shifting in sign bits         |
| `66 0F 71 /4 ib` | `PSRAW xmm1, imm8`      | SSE2  | Shift words in xmm1 right by imm8 while shifting in sign bits       |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` forms carry that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Shift packed words right arithmetic" (Section 5.4.6).

For `psraw mm0, 4`, words in hex, word 0 on the right:

```
word                   3       2       1       0
mm0                1234H   8001H   00FFH   F00FH
            ------------------------------------
psraw mm0, 4       0123H   F800H   000FH   FF00H
```

Each word shifts on its own, and copies of its sign bit come in at the top: 8001H and F00FH are
negative and fill with ones. A count above 15 leaves only the sign in every bit.

## Related

- [`vpsraw`](vpsraw.md) -- the VEX and EVEX forms.
- [`psrad`](psrad.md) -- shifts doublewords.
- [`psrlw`](psrlw.md) -- shifts right, logical.
- [`psllw`](psllw.md) -- shifts left.
