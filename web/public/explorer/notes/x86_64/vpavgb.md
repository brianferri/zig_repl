# `vpavgb` -- **V**EX-Encoded **P**acked **Av**era**g**e of **B**yte Integers

[PAVGB/PAVGW -- Average Packed Integers](sdm/pavgb.md)

## Opcodes

| Opcode                     | Instruction                            | CPUID                              | Description                                                                                                        |
| -------------------------- | -------------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F.WIG E0 /r`  | `VPAVGB xmm1, xmm2, xmm3/m128`         | AVX                                | Average packed unsigned byte integers from xmm3/m128 and xmm2 with rounding.                                       |
| `VEX.256.66.0F.WIG E0 /r`  | `VPAVGB ymm1, ymm2, ymm3/m256`         | AVX2                               | Average packed unsigned byte integers from ymm2, and ymm3/m256 with rounding and store to ymm1.                    |
| `EVEX.128.66.0F.WIG E0 /r` | `VPAVGB xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Average packed unsigned byte integers from xmm2, and xmm3/m128 with rounding and store to xmm1 under writemask k1. |
| `EVEX.256.66.0F.WIG E0 /r` | `VPAVGB ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Average packed unsigned byte integers from ymm2, and ymm3/m256 with rounding and store to ymm1 under writemask k1. |
| `EVEX.512.66.0F.WIG E0 /r` | `VPAVGB zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Average packed unsigned byte integers from zmm2, and zmm3/m512 with rounding and store to zmm1 under writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `B` comes from the rows' description: "Average packed unsigned byte
integers".

Each byte is `(SRC1 + SRC2 + 1) >> 1`, with a 9-bit sum before the shift. For
`vpavgb xmm1, xmm2, xmm3`, byte 0 on the right:

```
xmm2    255   14   13    0   11  100    9    8    7  200    4    3   10    0  255    1
xmm3      0    2    1    0   12  101    0    8    9  100    5    3   20    1  255    2
      --------------------------------------------------------------------------------
xmm1    128    8    7    0   12  101    5    8    8  150    5    3   15    1  255    2
```

A half rounds up: byte 0 is (1 + 2 + 1) >> 1 = 2. Byte 1 is 255 + 255 + 1 = 511, which needs the
ninth bit, and halves back to 255.

## Related

- [`pavgb`](pavgb.md) -- the legacy form.
- [`vpavgw`](vpavgw.md) -- averages unsigned words.
