# `blendps` -- **Blend** **P**acked **S**ingle Precision Floating-Point Values

[BLENDPS -- Blend Packed Single Precision Floating-Point Values](sdm/blendps.md)

## Opcodes

| Opcode              | Instruction                     | CPUID  | Description                                                                                                                              |
| ------------------- | ------------------------------- | ------ | ---------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 3A 0C /r ib` | `BLENDPS xmm1, xmm2/m128, imm8` | SSE4_1 | Select packed single precision floating-point values from xmm1 and xmm2/m128 from mask specified in imm8 and store the values into xmm1. |

Bit `i` of the immediate picks element `i`: 1 takes it from the source, 0 leaves the destination's.
For `blendps xmm1, xmm2, 0x05`, imm8 = 0101 in binary in its low four bits, lane 0 on the right:

```
lane           3   2   1   0
xmm1          a3  a2  a1  a0
xmm2          b3  b2  b1  b0
imm8 bit       0   1   0   1
            ----------------
xmm1          a3  b2  a1  b0
```

Bits 4 to 7 of the immediate aren't read: there are only four lanes.

## Related

- [`vblendps`](vblendps.md) -- the VEX form.
- [`blendvps`](blendvps.md) -- takes the mask from XMM0.
- [`blendpd`](blendpd.md) -- the double precision version.
- [`pblendw`](pblendw.md) -- blends words by an immediate.
