# `vpmulld` -- **V**EX-Encoded **P**acked **Mul**tiply, **L**ow Result of Signed **D**oublewords

[PMULLD/PMULLQ -- Multiply Packed Integers and Store Low Result](sdm/pmulld.md)

## Opcodes

| Opcode                      | Instruction                                     | CPUID                             | Description                                                                                                                                   |
| --------------------------- | ----------------------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 40 /r` | `VPMULLD xmm1, xmm2, xmm3/m128`                 | AVX                               | Multiply the packed dword signed integers in xmm2 and xmm3/m128 and store the low 32 bits of each product in xmm1.                            |
| `VEX.256.66.0F38.WIG 40 /r` | `VPMULLD ymm1, ymm2, ymm3/m256`                 | AVX2                              | Multiply the packed dword signed integers in ymm2 and ymm3/m256 and store the low 32 bits of each product in ymm1.                            |
| `EVEX.128.66.0F38.W0 40 /r` | `VPMULLD xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Multiply the packed dword signed integers in xmm2 and xmm3/m128/m32bcst and store the low 32 bits of each product in xmm1 under writemask k1. |
| `EVEX.256.66.0F38.W0 40 /r` | `VPMULLD ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Multiply the packed dword signed integers in ymm2 and ymm3/m256/m32bcst and store the low 32 bits of each product in ymm1 under writemask k1. |
| `EVEX.512.66.0F38.W0 40 /r` | `VPMULLD zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Multiply the packed dword signed integers in zmm2 and zmm3/m512/m32bcst and store the low 32 bits of each product in zmm1 under writemask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Multiply the packed dword signed
integers ... and store the low 32 bits of each product", give the rest.

For `vpmulld xmm1, xmm2, xmm3`, doubleword 0 on the right, values read as signed:

```
xmm2           -3          7     100000      65536
xmm3            5          6     100000      65536
      --------------------------------------------
xmm1          -15         42 1410065408          0
```

Doubleword 0 is 65536 x 65536 = 2 to the power 32, whose low 32 bits are zero; doubleword 1 is
10000000000, whose low 32 bits are 1410065408.

## Related

- [`pmulld`](pmulld.md) -- the legacy SSE4.1 form.
- [`vpmullw`](vpmullw.md) -- multiplies words.
- [`vpmuldq`](vpmuldq.md) -- stores the full quadword products of signed doublewords.
