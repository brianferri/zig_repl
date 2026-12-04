# `blendvpd` -- **Blend**, **V**ariable, **P**acked **D**ouble Precision Floating-Point Values

[BLENDVPD -- Variable Blend Packed Double Precision Floating-Point Values](sdm/blendvpd.md)

## Opcodes

| Opcode           | Instruction                         | CPUID  | Description                                                                                                                       |
| ---------------- | ----------------------------------- | ------ | --------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 38 15 /r` | `BLENDVPD xmm1, xmm2/m128 , <XMM0>` | SSE4_1 | Select packed double precision floating-point values from xmm1 and xmm2 from mask specified in XMM0 and store the values in xmm1. |

The mask is the sign bit of each element of XMM0, an implicit operand: a set bit takes the element
from the source, a clear bit leaves the destination's.
For `blendvpd xmm1, xmm2` with XMM0 in hex, lane 0 on the right:

```
lane                         1                 0
xmm0          7fffffffffffffff  8000000000000000
sign bit                     0                 1
xmm1                        a1                a0
xmm2                        b1                b0
            ------------------------------------
xmm1                        a1                b0
```

Only bit 63 of each lane counts, so a lane of all ones below the sign bit leaves the destination's.

## Related

- [`vblendvpd`](vblendvpd.md) -- the VEX form, with the mask as an explicit operand.
- [`blendpd`](blendpd.md) -- takes the mask from an immediate.
- [`blendvps`](blendvps.md) -- the single precision version.
- [`pblendvb`](pblendvb.md) -- blends bytes by XMM0.
