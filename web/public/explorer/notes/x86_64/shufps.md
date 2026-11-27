# `shufps` -- **Shuf**fle, **P**acked Interleave of Quadruplets of **S**ingle Precision Floating-Point Values

[SHUFPS -- Packed Interleave Shuffle of Quadruplets of Single Precision Floating-Point
Values](sdm/shufps.md)

## Opcodes

| Opcode           | Instruction                    | CPUID | Description                                                                                                                                     |
| ---------------- | ------------------------------ | ----- | ----------------------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F C6 /r ib` | `SHUFPS xmm1, xmm3/m128, imm8` | SSE   | Select from quadruplet of single precision floating-point values in xmm1 and xmm2/m128 using imm8, interleaved result pairs are stored in xmm1. |

The name reads the SDM's title with "Shuffle" moved first, where the mnemonic puts its `shuf`.

For `shufps xmm1, xmm2, 0x9c`, dword 0 on the right, each two-bit field of imm8 (binary
10 01 11 00) is the index of the dword its result takes, from `xmm1` for the low two results and
from `xmm2` for the high two:

```
dword            3     2     1     0
xmm1            a3    a2    a1    a0
xmm2            b3    b2    b1    b0
imm8            10    01    11    00
            ------------------------
xmm1            b2    b1    a3    a0
```

Field 11 under dword 1 picks a3, and field 10 under dword 3 picks b2.

## Related

- [`vshufps`](vshufps.md) -- the VEX and EVEX forms.
- [`shufpd`](shufpd.md) -- shuffles packed double precision values.
- [`unpcklps`](unpcklps.md), [`unpckhps`](unpckhps.md) -- interleave in a fixed order.
