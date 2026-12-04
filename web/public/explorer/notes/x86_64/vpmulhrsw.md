# `vpmulhrsw` -- **V**EX-Encoded **P**acked **Mul**tiply **H**igh with **R**ound and **S**cale of Signed **W**ords

[PMULHRSW -- Packed Multiply High With Round and Scale](sdm/pmulhrsw.md)

## Opcodes

| Opcode                       | Instruction                               | CPUID                              | Description                                                                                                     |
| ---------------------------- | ----------------------------------------- | ---------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 0B /r`  | `VPMULHRSW xmm1, xmm2, xmm3/m128`         | AVX                                | Multiply 16-bit signed words, scale and round signed doublewords, pack high 16 bits to xmm1.                    |
| `VEX.256.66.0F38.WIG 0B /r`  | `VPMULHRSW ymm1, ymm2, ymm3/m256`         | AVX2                               | Multiply 16-bit signed words, scale and round signed doublewords, pack high 16 bits to ymm1.                    |
| `EVEX.128.66.0F38.WIG 0B /r` | `VPMULHRSW xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Multiply 16-bit signed words, scale and round signed doublewords, pack high 16 bits to xmm1 under writemask k1. |
| `EVEX.256.66.0F38.WIG 0B /r` | `VPMULHRSW ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Multiply 16-bit signed words, scale and round signed doublewords, pack high 16 bits to ymm1 under writemask k1. |
| `EVEX.512.66.0F38.WIG 0B /r` | `VPMULHRSW zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Multiply 16-bit signed words, scale and round signed doublewords, pack high 16 bits to zmm1 under writemask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Multiply 16-bit signed words", give
the rest.

Each word is `temp[16:1]` of `temp := ((SRC1 * SRC2) >> 14) + 1`: the 32-bit product shifted right
by 15 with rounding. Read as fractions of 32768, 16384 is 0.5. For
`vpmulhrsw xmm1, xmm2, xmm3`, word 0 on the right:

```
xmm2      100  24576      1  32767 -32768   8192 -16384  16384
xmm3   -16384  16384  16384  32767 -32768   8192  16384  16384
      --------------------------------------------------------
xmm1      -50  12288      1  32766 -32768   2048  -8192   8192
```

Word 0 is 0.5 x 0.5 = 0.25, or 8192. Word 3 is -1 x -1 = 1, which a word can't represent: the result
is 32768, stored as -32768.

## Related

- [`pmulhrsw`](pmulhrsw.md) -- the legacy SSSE3 form.
- [`vpmulhw`](vpmulhw.md) -- stores the high 16 bits of each product.
