# `psllq` -- **P**acked **S**hift **L**eft **L**ogical of **Q**uadwords

[PSLLW/PSLLD/PSLLQ -- Shift Packed Data Left Logical](sdm/psllw.md)

## Opcodes

| Opcode           | Instruction             | CPUID | Description                                                     |
| ---------------- | ----------------------- | ----- | --------------------------------------------------------------- |
| `NP 0F F3 /r`    | `PSLLQ mm, mm/m64`      | MMX   | Shift quadword in mm left by mm/m64 while shifting in 0s.       |
| `66 0F F3 /r`    | `PSLLQ xmm1, xmm2/m128` | SSE2  | Shift quadwords in xmm1 left by xmm2/m128 while shifting in 0s. |
| `NP 0F 73 /6 ib` | `PSLLQ mm, imm8`        | MMX   | Shift quadword in mm left by imm8 while shifting in 0s.         |
| `66 0F 73 /6 ib` | `PSLLQ xmm1, imm8`      | SSE2  | Shift quadwords in xmm1 left by imm8 while shifting in 0s.      |

> See note in Section 2.5, "Intel(R) AVX and Intel(R) SSE Instruction Exception Classification,"
> in the Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 2A, and Section
> 25.25.3, "Exception Conditions of Legacy SIMD Instructions Operating on MMX Registers," in the
> Intel(R) 64 and IA-32 Architectures Software Developer's Manual, Volume 3B.

The `mm` forms carry that note in the SDM.

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf) of the SDM lists it as
"Shift packed quadword left logical" (Section 5.4.6).

For `psllq mm0, 8`, bytes in hex, byte 0 on the right:

```
byte               7   6   5   4   3   2   1   0
mm0               01  23  45  67  89  AB  CD  EF
            ------------------------------------
psllq mm0, 8      23  45  67  89  AB  CD  EF  00
```

A shift by 8 moves every byte up one place: byte 7 drops out and byte 0 fills with zeros. A count
above 63 clears the register.

## Related

- [`vpsllq`](vpsllq.md) -- the VEX and EVEX forms.
- [`psllw`](psllw.md), [`pslld`](pslld.md) -- shift words, doublewords.
- [`psrlq`](psrlq.md) -- shifts right, logical.
- [`pslldq`](pslldq.md) -- shifts the whole register left by bytes.
- [`vpsllvq`](vpsllvq.md) -- shifts each quadword by its own count.
