# `vpmulhuw` -- **V**EX-Encoded **P**acked **Mul**tiply, **H**igh Result of **U**nsigned **W**ords

[PMULHUW -- Multiply Packed Unsigned Integers and Store High Result](sdm/pmulhuw.md)

## Opcodes

| Opcode                     | Instruction                              | CPUID                              | Description                                                                                                                             |
| -------------------------- | ---------------------------------------- | ---------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG E4 /r`  | `VPMULHUW xmm1, xmm2, xmm3/m128`         | AVX                                | Multiply the packed unsigned word integers in xmm2 and xmm3/m128, and store the high 16 bits of the results in xmm1.                    |
| `VEX.256.66.0F.WIG E4 /r`  | `VPMULHUW ymm1, ymm2, ymm3/m256`         | AVX2                               | Multiply the packed unsigned word integers in ymm2 and ymm3/m256, and store the high 16 bits of the results in ymm1.                    |
| `EVEX.128.66.0F.WIG E4 /r` | `VPMULHUW xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Multiply the packed unsigned word integers in xmm2 and xmm3/m128, and store the high 16 bits of the results in xmm1 under writemask k1. |
| `EVEX.256.66.0F.WIG E4 /r` | `VPMULHUW ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Multiply the packed unsigned word integers in ymm2 and ymm3/m256, and store the high 16 bits of the results in ymm1 under writemask k1. |
| `EVEX.512.66.0F.WIG E4 /r` | `VPMULHUW zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Multiply the packed unsigned word integers in zmm2 and zmm3/m512, and store the high 16 bits of the results in zmm1 under writemask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Multiply the packed unsigned word
integers ... and store the high 16 bits of the results", give the rest.

For `vpmulhuw xmm1, xmm2, xmm3`, word 0 on the right, values read as unsigned:

```
xmm2       0 65535     2 40000  1000   256   300 65535
xmm3       9     1     3 40000  1000   256   300 65535
      ------------------------------------------------
xmm1       0     0     0 24414    15     1     1 65534
```

Word 0 is 65535 x 65535 = 4294836225, whose high 16 bits are 65534. Word 2 is 256 x 256 = 65536,
exactly 1 in the high half.

## Related

- [`pmulhuw`](pmulhuw.md) -- the legacy SSE form.
- [`vpmulhw`](vpmulhw.md) -- the signed counterpart.
- [`vpmullw`](vpmullw.md) -- stores the low 16 bits of each product.
