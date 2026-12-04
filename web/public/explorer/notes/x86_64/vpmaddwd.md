# `vpmaddwd` -- **V**EX-Encoded **P**acked **M**ultiply and **Add**, **W**ords to **D**oublewords

[PMADDWD -- Multiply and Add Packed Integers](sdm/pmaddwd.md)

## Opcodes

| Opcode                     | Instruction                              | CPUID                              | Description                                                                                                                                                |
| -------------------------- | ---------------------------------------- | ---------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG F5 /r`  | `VPMADDWD xmm1, xmm2, xmm3/m128`         | AVX                                | Multiply the packed word integers in xmm2 by the packed word integers in xmm3/m128, add adjacent doubleword results, and store in xmm1.                    |
| `VEX.256.66.0F.WIG F5 /r`  | `VPMADDWD ymm1, ymm2, ymm3/m256`         | AVX2                               | Multiply the packed word integers in ymm2 by the packed word integers in ymm3/m256, add adjacent doubleword results, and store in ymm1.                    |
| `EVEX.128.66.0F.WIG F5 /r` | `VPMADDWD xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Multiply the packed word integers in xmm2 by the packed word integers in xmm3/m128, add adjacent doubleword results, and store in xmm1 under writemask k1. |
| `EVEX.256.66.0F.WIG F5 /r` | `VPMADDWD ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Multiply the packed word integers in ymm2 by the packed word integers in ymm3/m256, add adjacent doubleword results, and store in ymm1 under writemask k1. |
| `EVEX.512.66.0F.WIG F5 /r` | `VPMADDWD zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Multiply the packed word integers in zmm2 by the packed word integers in zmm3/m512, add adjacent doubleword results, and store in zmm1 under writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `WD` comes from the rows: they "Multiply the packed word integers" and "add
adjacent doubleword results".

The sum wraps in one case only: "The (V)PMADDWD instruction wraps around only in one situation:
when the 2 pairs of words being operated on in a group are all 8000H. In this case, the result
wraps around to 80000000H."

For `vpmaddwd xmm1, xmm2, xmm3`, word and doubleword 0 on the right, values read as signed; each
doubleword of `xmm1` sits under the pair of words it comes from:

```
xmm2        7     -2   1000   1000      4      3 -32768 -32768
xmm3        1      5   1000   1000    100     10 -32768 -32768
      --------------------------------------------------------
xmm1              -3       2000000           430   -2147483648
```

Doubleword 1 is 3 x 10 + 4 x 100 = 430. Doubleword 0 is that one wrapping case:
2 x (-32768 x -32768) = 2147483648, one past the largest doubleword, read back as -2147483648.

## Related

- [`pmaddwd`](pmaddwd.md) -- the legacy form.
- [`vpmaddubsw`](vpmaddubsw.md) -- multiplies bytes and adds pairs into saturated words.
- [`vpmullw`](vpmullw.md) -- multiplies words and stores the low halves.
