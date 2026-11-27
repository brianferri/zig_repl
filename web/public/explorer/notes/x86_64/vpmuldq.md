# `vpmuldq` -- **V**EX-Encoded **P**acked **Mul**tiply of Signed **D**oublewords into **Q**uadwords

[PMULDQ -- Multiply Packed Doubleword Integers](sdm/pmuldq.md)

## Opcodes

| Opcode                      | Instruction                                     | CPUID                             | Description                                                                                                                                                              |
| --------------------------- | ----------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F38.WIG 28 /r` | `VPMULDQ xmm1, xmm2, xmm3/m128`                 | AVX                               | Multiply packed signed doubleword integers in xmm2 by packed signed doubleword integers in xmm3/m128, and store the quadword results in xmm1.                            |
| `VEX.256.66.0F38.WIG 28 /r` | `VPMULDQ ymm1, ymm2, ymm3/m256`                 | AVX2                              | Multiply packed signed doubleword integers in ymm2 by packed signed doubleword integers in ymm3/m256, and store the quadword results in ymm1.                            |
| `EVEX.128.66.0F38.W1 28 /r` | `VPMULDQ xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Multiply packed signed doubleword integers in xmm2 by packed signed doubleword integers in xmm3/m128/m64bcst, and store the quadword results in xmm1 using writemask k1. |
| `EVEX.256.66.0F38.W1 28 /r` | `VPMULDQ ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Multiply packed signed doubleword integers in ymm2 by packed signed doubleword integers in ymm3/m256/m64bcst, and store the quadword results in ymm1 using writemask k1. |
| `EVEX.512.66.0F38.W1 28 /r` | `VPMULDQ zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst` | AVX512F OR AVX10.1                | Multiply packed signed doubleword integers in zmm2 by packed signed doubleword integers in zmm3/m512/m64bcst, and store the quadword results in zmm1 using writemask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Multiply packed signed doubleword
integers ... and store the quadword results", give the rest.

For the AVX2 form `vpmuldq ymm1, ymm2, ymm3`, doubleword and quadword 0 on the right, values read
as signed; each quadword of `ymm1` sits under the two doublewords it replaces:

```
ymm2           44 2147483647         33    -100000         22          3         11         -2
ymm3           88          2         77     100000         66          5         55          3
      ----------------------------------------------------------------------------------------
ymm1              4294967294          -10000000000                    15                    -6
```

Only the even doublewords (0, 2, 4, 6) are sign-extended to 64 bits and multiplied; the odd ones
(11, 22, 33, 44 and their partners) don't reach the result.

## Related

- [`pmuldq`](pmuldq.md) -- the legacy SSE4.1 form.
- [`vpmuludq`](vpmuludq.md) -- the unsigned counterpart.
- [`vpmulld`](vpmulld.md) -- stores the low 32 bits of each doubleword product.
