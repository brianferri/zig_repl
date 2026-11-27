# `shufpd` -- **Shuf**fle, **P**acked Interleave of Pairs of **D**ouble Precision Floating-Point Values

[SHUFPD -- Packed Interleave Shuffle of Pairs of Double Precision Floating-Point
Values](sdm/shufpd.md)

## Opcodes

| Opcode           | Instruction                    | CPUID | Description                                                                                                                                                    |
| ---------------- | ------------------------------ | ----- | -------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F C6 /r ib` | `SHUFPD xmm1, xmm2/m128, imm8` | SSE2  | Shuffle two pairs of double precision floating-point values from xmm1 and xmm2/m128 using imm8 to select from each pair, interleaved result is stored in xmm1. |

The name puts "shuffle" before "packed", the reverse of the SDM's title.

For `shufpd xmm1, xmm2, 0x01`, quadword 0 on the right, bit 0 of imm8 picks which quadword of
`xmm1` goes low and bit 1 picks which quadword of `xmm2` goes high:

```
qword            1     0
xmm1            a1    a0
xmm2            b1    b0
imm8 bit         0     1
            ------------
xmm1            b0    a1
```

The 128-bit forms read only bits 0 and 1 of imm8.

## Related

- [`vshufpd`](vshufpd.md) -- the VEX and EVEX forms.
- [`shufps`](shufps.md) -- shuffles single precision values.
- [`unpckhpd`](unpckhpd.md), [`unpcklpd`](unpcklpd.md) -- interleave with a fixed selection.
