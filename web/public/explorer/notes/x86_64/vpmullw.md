# `vpmullw` -- **V**EX-Encoded **P**acked **Mul**tiply, **L**ow Result of Signed **W**ords

[PMULLW -- Multiply Packed Signed Integers and Store Low Result](sdm/pmullw.md)

## Opcodes

| Opcode                     | Instruction                             | CPUID                              | Description                                                                                                                          |
| -------------------------- | --------------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F.WIG D5 /r`  | `VPMULLW xmm1, xmm2, xmm3/m128`         | AVX                                | Multiply the packed dword signed integers in xmm2 and xmm3/m128 and store the low 32 bits of each product in xmm1.                   |
| `VEX.256.66.0F.WIG D5 /r`  | `VPMULLW ymm1, ymm2, ymm3/m256`         | AVX2                               | Multiply the packed signed word integers in ymm2 and ymm3/m256, and store the low 16 bits of the results in ymm1.                    |
| `EVEX.128.66.0F.WIG D5 /r` | `VPMULLW xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Multiply the packed signed word integers in xmm2 and xmm3/m128, and store the low 16 bits of the results in xmm1 under writemask k1. |
| `EVEX.256.66.0F.WIG D5 /r` | `VPMULLW ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Multiply the packed signed word integers in ymm2 and ymm3/m256, and store the low 16 bits of the results in ymm1 under writemask k1. |
| `EVEX.512.66.0F.WIG D5 /r` | `VPMULLW zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Multiply the packed signed word integers in zmm2 and zmm3/m512, and store the low 16 bits of the results in zmm1 under writemask k1. |

The VEX.128 row's description is the SDM's own text, which speaks of dwords and 32 bits; the
entry's Description section says the instruction "stores the low 16 bits of each intermediate
32-bit result in the destination operand".

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Multiply the packed signed word
integers ... and store the low 16 bits of the results", give the rest.

For `vpmullw xmm1, xmm2, xmm3`, word 0 on the right, values read as signed:

```
xmm2   -32768      2  32767     -1   1000    255   -300    300
xmm3        2      3  32767     -1   1000    255    300    300
      --------------------------------------------------------
xmm1        0      6      1      1  16960   -511 -24464  24464
```

Word 0 is 300 x 300 = 90000, which is 65536 + 24464: the low 16 bits keep 24464 and the 1 above
them goes to [`vpmulhw`](vpmulhw.md). Word 7 is -65536, whose low 16 bits are all zero.

## Related

- [`pmullw`](pmullw.md) -- the legacy MMX and SSE2 form.
- [`vpmulhw`](vpmulhw.md) -- stores the high 16 bits of each product.
- [`vpmulld`](vpmulld.md) -- multiplies doublewords.
