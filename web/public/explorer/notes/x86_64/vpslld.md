# `vpslld` -- **V**EX-Encoded **P**acked **S**hift **L**eft **L**ogical of **D**oublewords

[PSLLW/PSLLD/PSLLQ -- Shift Packed Data Left Logical](sdm/psllw.md)

## Opcodes

| Opcode                       | Instruction                                    | CPUID                             | Description                                                                                              |
| ---------------------------- | ---------------------------------------------- | --------------------------------- | -------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG F2 /r`    | `VPSLLD xmm1, xmm2, xmm3/m128`                 | AVX                               | Shift doublewords in xmm2 left by amount specified in xmm3/m128 while shifting in 0s.                    |
| `VEX.128.66.0F.WIG 72 /6 ib` | `VPSLLD xmm1, xmm2, imm8`                      | AVX                               | Shift doublewords in xmm2 left by imm8 while shifting in 0s.                                             |
| `VEX.256.66.0F.WIG F2 /r`    | `VPSLLD ymm1, ymm2, xmm3/m128`                 | AVX2                              | Shift doublewords in ymm2 left by amount specified in xmm3/m128 while shifting in 0s.                    |
| `VEX.256.66.0F.WIG 72 /6 ib` | `VPSLLD ymm1, ymm2, imm8`                      | AVX2                              | Shift doublewords in ymm2 left by imm8 while shifting in 0s.                                             |
| `EVEX.128.66.0F.W0 F2 /r`    | `VPSLLD xmm1 {k1}{z}, xmm2, xmm3/m128`         | (AVX512VL AND AVX512F) OR AVX10.1 | Shift doublewords in xmm2 left by amount specified in xmm3/m128 while shifting in 0s under writemask k1. |
| `EVEX.256.66.0F.W0 F2 /r`    | `VPSLLD ymm1 {k1}{z}, ymm2, xmm3/m128`         | (AVX512VL AND AVX512F) OR AVX10.1 | Shift doublewords in ymm2 left by amount specified in xmm3/m128 while shifting in 0s under writemask k1. |
| `EVEX.512.66.0F.W0 F2 /r`    | `VPSLLD zmm1 {k1}{z}, zmm2, xmm3/m128`         | AVX512F OR AVX10.1                | Shift doublewords in zmm2 left by amount specified in xmm3/m128 while shifting in 0s under writemask k1. |
| `EVEX.128.66.0F.W0 72 /6 ib` | `VPSLLD xmm1 {k1}{z}, xmm2/m128/m32bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift doublewords in xmm2/m128/m32bcst left by imm8 while shifting in 0s using writemask k1.             |
| `EVEX.256.66.0F.W0 72 /6 ib` | `VPSLLD ymm1 {k1}{z}, ymm2/m256/m32bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift doublewords in ymm2/m256/m32bcst left by imm8 while shifting in 0s using writemask k1.             |
| `EVEX.512.66.0F.W0 72 /6 ib` | `VPSLLD zmm1 {k1}{z}, zmm2/m512/m32bcst, imm8` | AVX512F OR AVX10.1                | Shift doublewords in zmm2/m512/m32bcst left by imm8 while shifting in 0s using writemask k1.             |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Shift doublewords", give the rest.

One count shifts every doubleword; it comes from `imm8` or from the low quadword of `xmm3`. For
the AVX2 forms `vpslld ymm1, ymm2, 4` and `vpslld ymm1, ymm2, 32`, doubleword 0 on the right, in
hex:

```
ymm2       80000000 abcdef01 00000001 7fffffff 000000f0 ffffffff 80000001 12345678
          ------------------------------------------------------------------------
count 4    00000000 bcdef010 00000010 fffffff0 00000f00 fffffff0 00000010 23456780
          ------------------------------------------------------------------------
count 32   00000000 00000000 00000000 00000000 00000000 00000000 00000000 00000000
```

A shift by 4 moves each doubleword one hex digit left and drops the top digit. A count above 31
clears every doubleword.

## Related

- [`pslld`](pslld.md) -- the legacy MMX and SSE2 form.
- [`vpsllw`](vpsllw.md), [`vpsllq`](vpsllq.md) -- the word and quadword forms.
- [`vpsrld`](vpsrld.md) -- shifts right, shifting in 0s.
- [`vpsrad`](vpsrad.md) -- shifts right, shifting in the sign bit.
