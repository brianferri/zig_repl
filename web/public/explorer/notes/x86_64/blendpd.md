# `blendpd` -- **Blend** **P**acked **D**ouble Precision Floating-Point Values

[BLENDPD -- Blend Packed Double Precision Floating-Point Values](sdm/blendpd.md)

## Opcodes

| Opcode              | Instruction                     | CPUID  | Description                                                                                                                              |
| ------------------- | ------------------------------- | ------ | ---------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 3A 0D /r ib` | `BLENDPD xmm1, xmm2/m128, imm8` | SSE4_1 | Select packed double precision floating-point values from xmm1 and xmm2/m128 from mask specified in imm8 and store the values into xmm1. |

Bit `i` of the immediate picks element `i`: 1 takes it from the source, 0 leaves the destination's.
For `blendpd xmm1, xmm2, 0x02`, imm8 = 10 in binary in its low two bits, lane 0 on the right:

```
lane           1   0
xmm1          a1  a0
xmm2          b1  b0
imm8 bit       1   0
            --------
xmm1          b1  a0
```

Only bits 0 and 1 of the immediate are read: there are two lanes.

## Related

- [`vblendpd`](vblendpd.md) -- the VEX form.
- [`blendvpd`](blendvpd.md) -- takes the mask from XMM0.
- [`blendps`](blendps.md) -- the single precision version.
- [`pblendw`](pblendw.md) -- blends words by an immediate.
