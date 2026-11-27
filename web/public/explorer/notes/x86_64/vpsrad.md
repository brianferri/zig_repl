# `vpsrad` -- **V**EX-Encoded **P**acked **S**hift **R**ight **A**rithmetic of **D**oublewords

[PSRAW/PSRAD/PSRAQ -- Shift Packed Data Right Arithmetic](sdm/psraw.md)

## Opcodes

| Opcode                       | Instruction                                    | CPUID                             | Description                                                                                                      |
| ---------------------------- | ---------------------------------------------- | --------------------------------- | ---------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG E2 /r`    | `VPSRAD xmm1, xmm2, xmm3/m128`                 | AVX                               | Shift doublewords in xmm2 right by amount specified in xmm3/m128 while shifting in sign bits.                    |
| `VEX.128.66.0F.WIG 72 /4 ib` | `VPSRAD xmm1, xmm2, imm8`                      | AVX                               | Shift doublewords in xmm2 right by imm8 while shifting in sign bits.                                             |
| `VEX.256.66.0F.WIG E2 /r`    | `VPSRAD ymm1, ymm2, xmm3/m128`                 | AVX2                              | Shift doublewords in ymm2 right by amount specified in xmm3/m128 while shifting in sign bits.                    |
| `VEX.256.66.0F.WIG 72 /4 ib` | `VPSRAD ymm1, ymm2, imm8`                      | AVX2                              | Shift doublewords in ymm2 right by imm8 while shifting in sign bits.                                             |
| `EVEX.128.66.0F.W0 E2 /r`    | `VPSRAD xmm1 {k1}{z}, xmm2, xmm3/m128`         | (AVX512VL AND AVX512F) OR AVX10.1 | Shift doublewords in xmm2 right by amount specified in xmm3/m128 while shifting in sign bits using writemask k1. |
| `EVEX.256.66.0F.W0 E2 /r`    | `VPSRAD ymm1 {k1}{z}, ymm2, xmm3/m128`         | (AVX512VL AND AVX512F) OR AVX10.1 | Shift doublewords in ymm2 right by amount specified in xmm3/m128 while shifting in sign bits using writemask k1. |
| `EVEX.512.66.0F.W0 E2 /r`    | `VPSRAD zmm1 {k1}{z}, zmm2, xmm3/m128`         | AVX512F OR AVX10.1                | Shift doublewords in zmm2 right by amount specified in xmm3/m128 while shifting in sign bits using writemask k1. |
| `EVEX.128.66.0F.W0 72 /4 ib` | `VPSRAD xmm1 {k1}{z}, xmm2/m128/m32bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift doublewords in xmm2/m128/m32bcst right by imm8 while shifting in sign bits using writemask k1.             |
| `EVEX.256.66.0F.W0 72 /4 ib` | `VPSRAD ymm1 {k1}{z}, ymm2/m256/m32bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift doublewords in ymm2/m256/m32bcst right by imm8 while shifting in sign bits using writemask k1.             |
| `EVEX.512.66.0F.W0 72 /4 ib` | `VPSRAD zmm1 {k1}{z}, zmm2/m512/m32bcst, imm8` | AVX512F OR AVX10.1                | Shift doublewords in zmm2/m512/m32bcst right by imm8 while shifting in sign bits using writemask k1.             |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Shift doublewords", give the rest.

One count shifts every doubleword; it comes from `imm8` or from the low quadword of `xmm3`. For
the AVX2 forms `vpsrad ymm1, ymm2, 4` and `vpsrad ymm1, ymm2, 32`, doubleword 0 on the right, in
hex:

```
ymm2       80000000 abcdef01 00000001 7fffffff 000000f0 ffffffff 80000001 12345678
          ------------------------------------------------------------------------
count 4    f8000000 fabcdef0 00000000 07ffffff 0000000f ffffffff f8000000 01234567
          ------------------------------------------------------------------------
count 32   ffffffff ffffffff 00000000 00000000 00000000 ffffffff ffffffff 00000000
```

The vacated bits copy the sign bit: 80000001 becomes f8000000 where [`vpsrld`](vpsrld.md) gives
08000000. A count above 31 is treated as 32, which leaves every doubleword all sign bits.

## Related

- [`psrad`](psrad.md) -- the legacy MMX and SSE2 form.
- [`vpsraw`](vpsraw.md), [`vpsraq`](vpsraq.md) -- the word and quadword forms.
- [`vpsrld`](vpsrld.md) -- shifts right, shifting in 0s.
- [`vpslld`](vpslld.md) -- shifts left.
