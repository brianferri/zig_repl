# `vpclmulqdq` -- **V**EX-Encoded **P**acked **C**arry-**L**ess **Mul**tiplication, **Q**uadwords to **D**ouble-**Q**uadword

[PCLMULQDQ -- Carry-Less Multiplication Quadword](sdm/pclmulqdq.md)

## Opcodes

| Opcode                           | Instruction                              | CPUID                            | Description                                                                                                                                                                                                                                                                |
| -------------------------------- | ---------------------------------------- | -------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F3A.WIG 44 /r ib`   | `VPCLMULQDQ xmm1, xmm2, xmm3/m128, imm8` | PCLMULQDQ AVX                    | Performs carry-less multiplication of one quadword of xmm2 by one quadword of xmm3/m128, stores the 128-bit result in xmm1. The immediate is used to determine which quadwords of xmm2 and xmm3/m128 should be used.                                                       |
| `VEX.256.66.0F3A.WIG 44 /r /ib`  | `VPCLMULQDQ ymm1, ymm2, ymm3/m256, imm8` | VPCLMULQDQ AVX                   | For each 128-bit lane, performs two carry-less multiplications of one quadword of ymm2 by one quadword of ymm3/m256, stores the two 128-bit results in ymm1. The immediate is used to determine which quadword in each 128-bit lane of ymm2 and ymm3/m256 should be used.  |
| `EVEX.128.66.0F3A.WIG 44 /r /ib` | `VPCLMULQDQ xmm1, xmm2, xmm3/m128, imm8` | VPCLMULQDQ (AVX512VL OR AVX10.1) | Performs carry-less multiplication of one quadword of xmm2 by one quadword of xmm3/m128, stores the 128-bit result in xmm1. The immediate is used to determine which quadwords of xmm2 and xmm3/m128 should be used.                                                       |
| `EVEX.256.66.0F3A.WIG 44 /r /ib` | `VPCLMULQDQ ymm1, ymm2, ymm3/m256, imm8` | VPCLMULQDQ (AVX512VL OR AVX10.1) | For each 128-bit lane, performs two carry-less multiplications of one quadword of ymm2 by one quadword of ymm3/m256, stores the two 128-bit results in ymm1. The immediate is used to determine which quadword in each 128-bit lane of ymm2 and ymm3/m256 should be used.  |
| `EVEX.512.66.0F3A.WIG 44 /r /ib` | `VPCLMULQDQ zmm1, zmm2, zmm3/m512, imm8` | VPCLMULQDQ (AVX512F OR AVX10.1)  | For each 128-bit lane, performs two carry-less multiplications of one quadword of zmm2 by one quadword of zmm3/m512, stores the four 128-bit results in zmm1. The immediate is used to determine which quadword in each 128-bit lane of zmm2 and zmm3/m512 should be used. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry's Description gives the `P`: it "Performs packed carry-less
multiplication of quadword pairs". The SDM doesn't spell out the trailing `DQ`; each product is a
"128-bit result", the operand type code "dq Double-quadword, regardless of operand-size attribute."
(Volume 2D, section A.2.2, page A-2).

The 256-bit form works on each 128-bit half on its own, with the same immediate for both. For
`vpclmulqdq ymm1, ymm2, ymm3, 0x10`, quadword 0 on the right, bit 0 of the immediate picks the low
quadword of each half of `ymm2` and bit 4 the high quadword of each half of `ymm3`:

```
qword                  3           2           1           0
ymm2                  a3          a2          a1          a0
ymm3                  b3          b2          b1          b0
            ------------------------------------------------
ymm1        [     a2 clmul b3      ][     a0 clmul b1      ]
```

Each `[ ... ]` is one 128-bit carry-less product (see [`pclmulqdq`](pclmulqdq.md) for one worked
out bit by bit). `a1`, `a3`, `b0` and `b2` don't reach the result.

## Related

- [`pclmulqdq`](pclmulqdq.md) -- the legacy form.
- [`vgf2p8mulb`](vgf2p8mulb.md) -- multiplies bytes in a Galois field.
