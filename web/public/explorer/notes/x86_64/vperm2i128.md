# `vperm2i128` -- **V**EX **Perm**ute Two (**2**) **I**nteger **128**-Bit Halves

[VPERM2I128 -- Permute Integer Values](sdm/vperm2i128.md)

## Opcodes

| Opcode                        | Instruction                              | CPUID | Description                                                                                          |
| ----------------------------- | ---------------------------------------- | ----- | ---------------------------------------------------------------------------------------------------- |
| `VEX.256.66.0F3A.W0 46 /r ib` | `VPERM2I128 ymm1, ymm2, ymm3/m256, imm8` | AVX2  | Permute 128-bit integer data in ymm2 and ymm3/mem using controls from imm8 and store result in ymm1. |

The entry title gives Permute Integer Values and the opcode table the 128-bit data; the SDM doesn't
spell out the 2, read here as the two source operands it permutes from. The `V` stands for the VEX
prefix: "If the VEX prefix is present all the operands are valid and the mnemonic is usually
prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Bits 1:0 of imm8 pick the low half of the result and bits 5:4 the high half: 0 or 1 names the
low or high half of `ymm2`, and 2 or 3 the low or high half of `ymm3`. Bit 3 zeroes the low half
and bit 7 the high half. For `vperm2i128 ymm1, ymm2, ymm3, imm8`, half 0 (bits 127:0) on the
right, with the result for two immediates:

```
half                 1     0
ymm2                a1    a0
ymm3                b1    b0
                ------------
imm8 = 0x31         b1    a1
imm8 = 0x28         b0     0
```

0x31 gathers the high halves of both sources. In 0x28, bit 3 zeroes the low half and bits 5:4
are 10 and pick b0.

## Related

- [`vperm2f128`](vperm2f128.md) -- the floating-point version.
- [`vpermq`](vpermq.md) -- permutes quadwords within one register.
- [`vextracti128`](vextracti128.md), [`vinserti128`](vinserti128.md) -- move one 128-bit half.
