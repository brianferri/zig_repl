# `vpblendvb` -- **V**EX-Encoded **P**acked **Blend**, **V**ariable, of **B**ytes

[PBLENDVB -- Variable Blend Packed Bytes](sdm/pblendvb.md)

## Opcodes

| Opcode                          | Instruction                             | CPUID | Description                                                                                                                         |
| ------------------------------- | --------------------------------------- | ----- | ----------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.W0 4C /r /is4` | `VPBLENDVB xmm1, xmm2, xmm3/m128, xmm4` | AVX   | Select byte values from xmm2 and xmm3/m128 using mask bits in the specified mask register, xmm4, and store the values into xmm1.    |
| `VEX.256.66.0F3A.W0 4C /r /is4` | `VPBLENDVB ymm1, ymm2, ymm3/m256, ymm4` | AVX2  | Select byte values from ymm2 and ymm3/m256 from mask specified in the high bit of each byte in ymm4 and store the values into ymm1. |

The entry title names the instruction ("Variable Blend Packed Bytes", reordered here to follow the
letters), and the `V` in front stands for its VEX prefix: "If the VEX prefix is present all the
operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

The VEX forms take the mask from a fourth register: "VPBLENDVB permits the mask to be any XMM or
YMM register. In contrast, PBLENDVB treats XMM0 implicitly as the mask and do not support
non-destructive destination operation."

For `vpblendvb xmm1, xmm2, xmm3, xmm4` with `xmm4` in hex, byte 0 on the right:

```
lane           15   14   13   12   11   10    9    8    7    6    5    4    3    2    1    0
xmm4           00   00   ff   ff   80   00   80   00   40   fe   c0   01   00   ff   7f   80
sign bit        0    0    1    1    1    0    1    0    0    1    1    0    0    1    0    1
xmm2          a15  a14  a13  a12  a11  a10   a9   a8   a7   a6   a5   a4   a3   a2   a1   a0
xmm3          b15  b14  b13  b12  b11  b10   b9   b8   b7   b6   b5   b4   b3   b2   b1   b0
            --------------------------------------------------------------------------------
xmm1          a15  a14  b13  b12  b11  a10   b9   a8   a7   b6   b5   a4   a3   b2   a1   b0
```

A set bit 7 takes the byte from `xmm3`, a clear one from `xmm2`, and bits 128 and up are zeroed.
The 256-bit form does the same for all 32 bytes.

## Related

- [`pblendvb`](pblendvb.md) -- the legacy SSE4.1 form, with the mask in XMM0.
- [`vpblendw`](vpblendw.md) -- blends words under an immediate mask.
- [`vblendvps`](vblendvps.md), [`vblendvpd`](vblendvpd.md) -- blend single and double precision
  values by a variable mask.
