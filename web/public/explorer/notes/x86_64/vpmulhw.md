# `vpmulhw` -- **V**EX-Encoded **P**acked **Mul**tiply, **H**igh Result of Signed **W**ords

[PMULHW -- Multiply Packed Signed Integers and Store High Result](sdm/pmulhw.md)

## Opcodes

| Opcode                     | Instruction                             | CPUID                              | Description                                                                                                                           |
| -------------------------- | --------------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG E5 /r`  | `VPMULHW xmm1, xmm2, xmm3/m128`         | AVX                                | Multiply the packed signed word integers in xmm2 and xmm3/m128, and store the high 16 bits of the results in xmm1.                    |
| `VEX.256.66.0F.WIG E5 /r`  | `VPMULHW ymm1, ymm2, ymm3/m256`         | AVX2                               | Multiply the packed signed word integers in ymm2 and ymm3/m256, and store the high 16 bits of the results in ymm1.                    |
| `EVEX.128.66.0F.WIG E5 /r` | `VPMULHW xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Multiply the packed signed word integers in xmm2 and xmm3/m128, and store the high 16 bits of the results in xmm1 under writemask k1. |
| `EVEX.256.66.0F.WIG E5 /r` | `VPMULHW ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Multiply the packed signed word integers in ymm2 and ymm3/m256, and store the high 16 bits of the results in ymm1 under writemask k1. |
| `EVEX.512.66.0F.WIG E5 /r` | `VPMULHW zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Multiply the packed signed word integers in zmm2 and zmm3/m512, and store the high 16 bits of the results in zmm1 under writemask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Multiply the packed signed word
integers ... and store the high 16 bits of the results", give the rest.

For `vpmulhw xmm1, xmm2, xmm3`, word 0 on the right, values read as signed, the same words as the
[`vpmullw`](vpmullw.md) figure:

```
xmm2   -32768      2  32767     -1   1000    255   -300    300
xmm3        2      3  32767     -1   1000    255    300    300
      --------------------------------------------------------
xmm1       -1      0  16383      0     15      0     -2      1
```

Word 0 is 90000 = 1 x 65536 + 24464, so the high half is 1 and `vpmullw` returns 24464. Word 1 is
-90000 = -2 x 65536 + 41072: the high half of a negative product rounds down.

## Related

- [`pmulhw`](pmulhw.md) -- the legacy MMX and SSE2 form.
- [`vpmulhuw`](vpmulhuw.md) -- the unsigned counterpart.
- [`vpmullw`](vpmullw.md) -- stores the low 16 bits of each product.
- [`vpmulhrsw`](vpmulhrsw.md) -- scales and rounds before taking the high 16 bits.
