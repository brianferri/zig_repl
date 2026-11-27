# `psrad` -- **P**acked **S**hift **R**ight **A**rithmetic of **D**oublewords

[PSRAW/PSRAD/PSRAQ -- Shift Packed Data Right Arithmetic](sdm/psraw.md)

## Opcodes

| Opcode           | Instruction             | CPUID | Description                                                               |
| ---------------- | ----------------------- | ----- | ------------------------------------------------------------------------- |
| `NP 0F E2 /r`    | `PSRAD mm, mm/m64`      | MMX   | Shift doublewords in mm right by mm/m64 while shifting in sign bits.      |
| `66 0F E2 /r`    | `PSRAD xmm1, xmm2/m128` | SSE2  | Shift doubleword in xmm1 right by xmm2 /m128 while shifting in sign bits. |
| `NP 0F 72 /4 ib` | `PSRAD mm, imm8`        | MMX   | Shift doublewords in mm right by imm8 while shifting in sign bits.        |
| `66 0F 72 /4 ib` | `PSRAD xmm1, imm8`      | SSE2  | Shift doublewords in xmm1 right by imm8 while shifting in sign bits.      |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` forms carry that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Shift packed doublewords right arithmetic" (Section 5.4.6).

For `psrad mm0, 4`, doublewords in hex, doubleword 0 on the right:

```
doubleword                 1           0
mm0                12345678H   80000001H
            ----------------------------
psrad mm0, 4       01234567H   F8000000H
```

Copies of each doubleword's sign bit come in at the top: 80000001H is negative and fills with ones.
A count above 31 leaves only the sign in every bit.

## Related

- [`vpsrad`](vpsrad.md) -- the VEX and EVEX forms.
- [`psraw`](psraw.md) -- shifts words.
- [`vpsraq`](vpsraq.md) -- shifts quadwords, EVEX only.
- [`psrld`](psrld.md) -- shifts right, logical.
- [`pslld`](pslld.md) -- shifts left.
- [`vpsravd`](vpsravd.md) -- shifts each doubleword by its own count.
