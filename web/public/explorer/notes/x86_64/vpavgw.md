# `vpavgw` -- **V**EX-Encoded **P**acked **Av**era**g**e of **W**ord Integers

[PAVGB/PAVGW -- Average Packed Integers](sdm/pavgb.md)

## Opcodes

| Opcode                     | Instruction                            | CPUID                              | Description                                                                                          |
| -------------------------- | -------------------------------------- | ---------------------------------- | ---------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG E3 /r`  | `VPAVGW xmm1, xmm2, xmm3/m128`         | AVX                                | Average packed unsigned word integers from xmm3/m128 and xmm2 with rounding.                         |
| `VEX.256.66.0F.WIG E3 /r`  | `VPAVGW ymm1, ymm2, ymm3/m256`         | AVX2                               | Average packed unsigned word integers from ymm2, ymm3/m256 with rounding to ymm1.                    |
| `EVEX.128.66.0F.WIG E3 /r` | `VPAVGW xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Average packed unsigned word integers from xmm2, xmm3/m128 with rounding to xmm1 under writemask k1. |
| `EVEX.256.66.0F.WIG E3 /r` | `VPAVGW ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Average packed unsigned word integers from ymm2, ymm3/m256 with rounding to ymm1 under writemask k1. |
| `EVEX.512.66.0F.WIG E3 /r` | `VPAVGW zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Average packed unsigned word integers from zmm2, zmm3/m512 with rounding to zmm1 under writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `W` comes from the rows' description: "Average packed unsigned word
integers".

Each word is `(SRC1 + SRC2 + 1) >> 1`, with a 17-bit sum before the shift. For
`vpavgw xmm1, xmm2, xmm3`, word 0 on the right:

```
xmm2       8     7 40000     3  1000     0 65535     1
xmm3       0     9 20000     3  2001     1 65535     2
      ------------------------------------------------
xmm1       4     8 30000     3  1501     1 65535     2
```

A half rounds up: word 0 is (1 + 2 + 1) >> 1 = 2. Word 1 sums to 131071, which needs the
seventeenth bit, and halves back to 65535.

## Related

- [`pavgw`](pavgw.md) -- the legacy form.
- [`vpavgb`](vpavgb.md) -- averages unsigned bytes.
