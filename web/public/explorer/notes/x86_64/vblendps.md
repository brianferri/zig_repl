# `vblendps` -- **V**EX-Encoded **Blend** **P**acked **S**ingle Precision Floating-Point Values

[BLENDPS -- Blend Packed Single Precision Floating-Point Values](sdm/blendps.md)

## Opcodes

| Opcode                         | Instruction                            | CPUID | Description                                                                                                                  |
| ------------------------------ | -------------------------------------- | ----- | ---------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.WIG 0C /r ib` | `VBLENDPS xmm1, xmm2, xmm3/m128, imm8` | AVX   | Select packed single precision floating-point values from xmm2 and xmm3/m128 from mask in imm8 and store the values in xmm1. |
| `VEX.256.66.0F3A.WIG 0C /r ib` | `VBLENDPS ymm1, ymm2, ymm3/m256, imm8` | AVX   | Select packed single precision floating-point values from ymm2 and ymm3/m256 from mask in imm8 and store the values in ymm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Bit `i` of the immediate picks element `i`: 1 takes it from the third operand, 0 from the second.
For `vblendps ymm1, ymm2, ymm3, 0xa5`, imm8 = 10100101 in binary, lane 0 on the right:

```
lane           7   6   5   4   3   2   1   0
ymm2          a7  a6  a5  a4  a3  a2  a1  a0
ymm3          b7  b6  b5  b4  b3  b2  b1  b0
imm8 bit       1   0   1   0   0   1   0   1
            --------------------------------
ymm1          b7  a6  b5  a4  a3  b2  a1  b0
```

The 256-bit form reads all eight bits, one per lane; the 128-bit form reads bits 0 to 3 and
zeroes bits 128 and up.

## Related

- [`blendps`](blendps.md) -- the legacy SSE4.1 form.
- [`vblendvps`](vblendvps.md) -- takes the mask from a register.
- [`vblendpd`](vblendpd.md) -- the double precision form.
- [`vpblendw`](vpblendw.md) -- blends words.
