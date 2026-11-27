# `vblendpd` -- **V**EX-Encoded **Blend** **P**acked **D**ouble Precision Floating-Point Values

[BLENDPD -- Blend Packed Double Precision Floating-Point Values](sdm/blendpd.md)

## Opcodes

| Opcode                         | Instruction                            | CPUID | Description                                                                                                                  |
| ------------------------------ | -------------------------------------- | ----- | ---------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.WIG 0D /r ib` | `VBLENDPD xmm1, xmm2, xmm3/m128, imm8` | AVX   | Select packed double precision floating-point Values from xmm2 and xmm3/m128 from mask in imm8 and store the values in xmm1. |
| `VEX.256.66.0F3A.WIG 0D /r ib` | `VBLENDPD ymm1, ymm2, ymm3/m256, imm8` | AVX   | Select packed double precision floating-point Values from ymm2 and ymm3/m256 from mask in imm8 and store the values in ymm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Bit `i` of the immediate picks element `i`: 1 takes it from the third operand, 0 from the second.
For `vblendpd ymm1, ymm2, ymm3, 0x06`, imm8 = 0110 in binary in its low four bits, lane 0 on the
right:

```
lane           3   2   1   0
ymm2          a3  a2  a1  a0
ymm3          b3  b2  b1  b0
imm8 bit       0   1   1   0
            ----------------
ymm1          a3  b2  b1  a0
```

The 256-bit form reads bits 0 to 3; the 128-bit form reads bits 0 and 1 and zeroes bits 128 and
up.

## Related

- [`blendpd`](blendpd.md) -- the legacy SSE4.1 form.
- [`vblendvpd`](vblendvpd.md) -- takes the mask from a register.
- [`vblendps`](vblendps.md) -- the single precision form.
