# `blendvps` -- **Blend**, **V**ariable, **P**acked **S**ingle Precision Floating-Point Values

[BLENDVPS -- Variable Blend Packed Single Precision Floating-Point Values](sdm/blendvps.md)

## Opcodes

| Opcode           | Instruction                        | CPUID  | Description                                                                                                                              |
| ---------------- | ---------------------------------- | ------ | ---------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 38 14 /r` | `BLENDVPS xmm1, xmm2/m128, <XMM0>` | SSE4_1 | Select packed single precision floating-point values from xmm1 and xmm2/m128 from mask specified in XMM0 and store the values into xmm1. |

The mask is the sign bit of each element of XMM0, an implicit operand: a set bit takes the element
from the source, a clear bit leaves the destination's.
For `blendvps xmm1, xmm2` with XMM0 in hex, lane 0 on the right:

```
lane                 3         2         1         0
xmm0          00000000  ffffffff  7fffffff  80000000
sign bit             0         1         0         1
xmm1                a3        a2        a1        a0
xmm2                b3        b2        b1        b0
            ----------------------------------------
xmm1                a3        b2        a1        b0
```

Only bit 31 of each lane counts: `80000000` selects like `ffffffff`, and `7fffffff` leaves the
destination's like `00000000`.

## Related

- [`vblendvps`](vblendvps.md) -- the VEX form, with the mask as an explicit operand.
- [`blendps`](blendps.md) -- takes the mask from an immediate.
- [`blendvpd`](blendvpd.md) -- the double precision version.
- [`pblendvb`](pblendvb.md) -- blends bytes by XMM0.
