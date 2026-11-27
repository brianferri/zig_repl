# `vperm2f128` -- **V**EX-Encoded **Perm**ute **2** **F**loating-Point **128**-Bit Fields

[VPERM2F128 -- Permute Floating-Point Values](sdm/vperm2f128.md)

## Opcodes

| Opcode                        | Instruction                              | CPUID | Description                                                                                                   |
| ----------------------------- | ---------------------------------------- | ----- | ------------------------------------------------------------------------------------------------------------- |
| `VEX.256.66.0F3A.W0 06 /r ib` | `VPERM2F128 ymm1, ymm2, ymm3/m256, imm8` | AVX   | Permute 128-bit floating-point fields in ymm2 and ymm3/mem using controls from imm8 and store result in ymm1. |

The `V` stands for the VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title gives "Permute Floating-Point Values" and the row's description
the "128-bit floating-point fields"; the SDM doesn't spell out the `2`.

The immediate picks each half of the result: "Imm8[1:0] select the source for the first
destination 128-bit field, imm8[5:4] select the source for the second destination field. If
imm8[3] is set, the low 128-bit field is zeroed. If imm8[7] is set, the high 128-bit field is
zeroed."

A selector of 0 or 1 names the low or high half of `ymm2`, and 2 or 3 the low or high half of
`ymm3`. For `vperm2f128 ymm1, ymm2, ymm3, imm8`, half 0 (bits 127:0) on the right, with the
result for two immediates:

```
half                 1     0
ymm2                a1    a0
ymm3                b1    b0
                ------------
imm8 = 0x21         b0    a1
imm8 = 0x83          0    b1
```

In 0x21, bits 1:0 are 01 and pick a1, and bits 5:4 are 10 and pick b0. In 0x83, bit 7 zeroes
the high half and bits 1:0 are 11 and pick b1.

## Related

- [`vperm2i128`](vperm2i128.md) -- the AVX2 form for integer values.
- [`vinsertf128`](vinsertf128.md) -- inserts one 128-bit field.
- [`vextractf128`](vextractf128.md) -- extracts one 128-bit field.
- [`vpermilps`](vpermilps.md), [`vpermilpd`](vpermilpd.md) -- permute elements within each 128-bit
  lane.
