# `vpmuludq` -- **V**EX-Encoded **P**acked **Mul**tiply of **U**nsigned **D**oublewords into **Q**uadwords

[PMULUDQ -- Multiply Packed Unsigned Doubleword Integers](sdm/pmuludq.md)

## Opcodes

| Opcode                    | Instruction                                      | CPUID                             | Description                                                                                                                                                                  |
| ------------------------- | ------------------------------------------------ | --------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG F4 /r` | `VPMULUDQ xmm1, xmm2, xmm3/m128`                 | AVX                               | Multiply packed unsigned doubleword integers in xmm2 by packed unsigned doubleword integers in xmm3/m128, and store the quadword results in xmm1.                            |
| `VEX.256.66.0F.WIG F4 /r` | `VPMULUDQ ymm1, ymm2, ymm3/m256`                 | AVX2                              | Multiply packed unsigned doubleword integers in ymm2 by packed unsigned doubleword integers in ymm3/m256, and store the quadword results in ymm1.                            |
| `EVEX.128.66.0F.W1 F4 /r` | `VPMULUDQ xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Multiply packed unsigned doubleword integers in xmm2 by packed unsigned doubleword integers in xmm3/m128/m64bcst, and store the quadword results in xmm1 under writemask k1. |
| `EVEX.256.66.0F.W1 F4 /r` | `VPMULUDQ ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Multiply packed unsigned doubleword integers in ymm2 by packed unsigned doubleword integers in ymm3/m256/m64bcst, and store the quadword results in ymm1 under writemask k1. |
| `EVEX.512.66.0F.W1 F4 /r` | `VPMULUDQ zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst` | AVX512F OR AVX10.1                | Multiply packed unsigned doubleword integers in zmm2 by packed unsigned doubleword integers in zmm3/m512/m64bcst, and store the quadword results in zmm1 under writemask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Multiply packed unsigned doubleword
integers ... and store the quadword results", give the rest.

For the AVX2 form `vpmuludq ymm1, ymm2, ymm3`, doubleword and quadword 0 on the right, values read
as unsigned; each quadword of `ymm1` sits under the two doublewords it replaces:

```
ymm2           44      65536         33     100000         22          3         11 4294967295
ymm3           88      65536         77     100000         66          5         55 4294967295
      ----------------------------------------------------------------------------------------
ymm1              4294967296           10000000000                    15  18446744065119617025
```

Only the even doublewords (0, 2, 4, 6) are multiplied, each into a full 64-bit product; the odd
ones (11, 22, 33, 44 and their partners) don't reach the result.

## Related

- [`pmuludq`](pmuludq.md) -- the legacy SSE2 form.
- [`vpmuldq`](vpmuldq.md) -- the signed counterpart.
- [`vpmulld`](vpmulld.md) -- stores the low 32 bits of each doubleword product.
