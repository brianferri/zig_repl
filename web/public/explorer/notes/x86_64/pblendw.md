# `pblendw` -- **P**acked **Blend** of **W**ords

[PBLENDW -- Blend Packed Words](sdm/pblendw.md)

## Opcodes

| Opcode              | Instruction                     | CPUID  | Description                                                                                      |
| ------------------- | ------------------------------- | ------ | ------------------------------------------------------------------------------------------------ |
| `66 0F 3A 0E /r ib` | `PBLENDW xmm1, xmm2/m128, imm8` | SSE4_1 | Select words from xmm1 and xmm2/m128 from mask specified in imm8 and store the values into xmm1. |

Bit `i` of the immediate picks word `i`: 1 takes it from the source, 0 leaves the destination's.
For `pblendw xmm1, xmm2, 0x96`, imm8 = 10010110 in binary, word 0 on the right:

```
lane           7   6   5   4   3   2   1   0
xmm1          a7  a6  a5  a4  a3  a2  a1  a0
xmm2          b7  b6  b5  b4  b3  b2  b1  b0
imm8 bit       1   0   0   1   0   1   1   0
            --------------------------------
xmm1          b7  a6  a5  b4  a3  b2  b1  a0
```

## Related

- [`vpblendw`](vpblendw.md) -- the VEX form.
- [`pblendvb`](pblendvb.md) -- blends bytes by XMM0.
- [`vpblendd`](vpblendd.md) -- blends doublewords by an immediate.
- [`blendps`](blendps.md) -- blends single precision elements by an immediate.
