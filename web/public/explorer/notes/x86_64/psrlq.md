# `psrlq` -- **P**acked **S**hift **R**ight **L**ogical of **Q**uadwords

[PSRLW/PSRLD/PSRLQ -- Shift Packed Data Right Logical](sdm/psrlw.md)

## Opcodes

| Opcode           | Instruction             | CPUID | Description                                                                          |
| ---------------- | ----------------------- | ----- | ------------------------------------------------------------------------------------ |
| `NP 0F D3 /r`    | `PSRLQ mm, mm/m64`      | MMX   | Shift mm right by amount specified in mm/m64 while shifting in 0s.                   |
| `66 0F D3 /r`    | `PSRLQ xmm1, xmm2/m128` | SSE2  | Shift quadwords in xmm1 right by amount specified in xmm2/m128 while shifting in 0s. |
| `NP 0F 73 /2 ib` | `PSRLQ mm, imm8`        | MMX   | Shift mm right by imm8 while shifting in 0s.                                         |
| `66 0F 73 /2 ib` | `PSRLQ xmm1, imm8`      | SSE2  | Shift quadwords in xmm1 right by imm8 while shifting in 0s.                          |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` forms carry that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Shift packed quadword right logical" (Section 5.4.6).

For `psrlq mm0, 8`, bytes in hex, byte 0 on the right:

```
byte               7   6   5   4   3   2   1   0
mm0               01  23  45  67  89  AB  CD  EF
            ------------------------------------
psrlq mm0, 8      00  01  23  45  67  89  AB  CD
```

A shift by 8 moves every byte down one place: byte 0 drops out and byte 7 fills with zeros. A count
above 63 clears the register.

## Related

- [`vpsrlq`](vpsrlq.md) -- the VEX and EVEX forms.
- [`psrlw`](psrlw.md), [`psrld`](psrld.md) -- shift words, doublewords.
- [`psllq`](psllq.md) -- shifts left.
- [`psrldq`](psrldq.md) -- shifts the whole register right by bytes.
- [`vpsrlvq`](vpsrlvq.md) -- shifts each quadword by its own count.
