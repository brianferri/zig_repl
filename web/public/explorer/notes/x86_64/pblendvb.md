# `pblendvb` -- **P**acked **Blend**, **V**ariable, **B**ytes

[PBLENDVB -- Variable Blend Packed Bytes](sdm/pblendvb.md)

## Opcodes

| Opcode           | Instruction                        | CPUID  | Description                                                                                                                         |
| ---------------- | ---------------------------------- | ------ | ----------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 38 10 /r` | `PBLENDVB xmm1, xmm2/m128, <XMM0>` | SSE4_1 | Select byte values from xmm1 and xmm2/m128 from mask specified in the high bit of each byte in XMM0 and store the values into xmm1. |

The mask is the high bit of each byte of XMM0, an implicit operand: a set bit takes the byte from
the source, a clear bit leaves the destination's.
For `pblendvb xmm1, xmm2` with XMM0 in hex, byte 0 on the right:

```
lane           15   14   13   12   11   10    9    8    7    6    5    4    3    2    1    0
xmm0           00   00   ff   ff   80   00   80   00   40   fe   c0   01   00   ff   7f   80
sign bit        0    0    1    1    1    0    1    0    0    1    1    0    0    1    0    1
xmm1          a15  a14  a13  a12  a11  a10   a9   a8   a7   a6   a5   a4   a3   a2   a1   a0
xmm2          b15  b14  b13  b12  b11  b10   b9   b8   b7   b6   b5   b4   b3   b2   b1   b0
            --------------------------------------------------------------------------------
xmm1          a15  a14  b13  b12  b11  a10   b9   a8   a7   b6   b5   a4   a3   b2   a1   b0
```

Only bit 7 of each mask byte counts: `80`, `c0`, `fe` and `ff` select, `7f`, `40` and `01` don't.

## Related

- [`vpblendvb`](vpblendvb.md) -- the VEX form, with the mask as an explicit operand.
- [`pblendw`](pblendw.md) -- blends words by an immediate.
- [`blendvps`](blendvps.md), [`blendvpd`](blendvpd.md) -- blend floating-point elements by XMM0.
