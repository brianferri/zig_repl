# `vpblendd` -- **V**EX **P**acked **Blend** of **D**words

[VPBLENDD -- Blend Packed Dwords](sdm/vpblendd.md)

## Opcodes

| Opcode                        | Instruction                            | CPUID | Description                                                                                       |
| ----------------------------- | -------------------------------------- | ----- | ------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.W0 02 /r ib` | `VPBLENDD xmm1, xmm2, xmm3/m128, imm8` | AVX2  | Select dwords from xmm2 and xmm3/m128 from mask specified in imm8 and store the values into xmm1. |
| `VEX.256.66.0F3A.W0 02 /r ib` | `VPBLENDD ymm1, ymm2, ymm3/m256, imm8` | AVX2  | Select dwords from ymm2 and ymm3/m256 from mask specified in imm8 and store the values into ymm1. |

The `V` stands for the VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Bit `i` of the immediate picks doubleword `i`: 1 takes it from the second source, 0 from the
first. For `vpblendd ymm1, ymm2, ymm3, 0x3c`, imm8 = 00111100 in binary, doubleword 0 on the
right:

```
lane           7   6   5   4   3   2   1   0
ymm2          a7  a6  a5  a4  a3  a2  a1  a0
ymm3          b7  b6  b5  b4  b3  b2  b1  b0
imm8 bit       0   0   1   1   1   1   0   0
            --------------------------------
ymm1          a7  a6  b5  b4  b3  b2  a1  a0
```

The 128-bit form reads bits 0 to 3 and zeroes bits 128 and up.

## Related

- [`vpblendw`](vpblendw.md), [`pblendw`](pblendw.md) -- blend words by an immediate.
- [`vblendps`](vblendps.md) -- blends single precision elements by an immediate.
- [`vpblendvb`](vpblendvb.md) -- blends bytes by a mask register.
