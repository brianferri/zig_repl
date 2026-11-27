# `vpsrlq` -- **V**EX-Encoded **P**acked **S**hift **R**ight **L**ogical of **Q**uadwords

[PSRLW/PSRLD/PSRLQ -- Shift Packed Data Right Logical](sdm/psrlw.md)

## Opcodes

| Opcode                       | Instruction                                    | CPUID                             | Description                                                                                             |
| ---------------------------- | ---------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG D3 /r`    | `VPSRLQ xmm1, xmm2, xmm3/m128`                 | AVX                               | Shift quadwords in xmm2 right by amount specified in xmm3/m128 while shifting in 0s.                    |
| `VEX.128.66.0F.WIG 73 /2 ib` | `VPSRLQ xmm1, xmm2, imm8`                      | AVX                               | Shift quadwords in xmm2 right by imm8 while shifting in 0s.                                             |
| `VEX.256.66.0F.WIG D3 /r`    | `VPSRLQ ymm1, ymm2, xmm3/m128`                 | AVX2                              | Shift quadwords in ymm2 right by amount specified in xmm3/m128 while shifting in 0s.                    |
| `VEX.256.66.0F.WIG 73 /2 ib` | `VPSRLQ ymm1, ymm2, imm8`                      | AVX2                              | Shift quadwords in ymm2 right by imm8 while shifting in 0s.                                             |
| `EVEX.128.66.0F.W1 D3 /r`    | `VPSRLQ xmm1 {k1}{z}, xmm2, xmm3/m128`         | (AVX512VL AND AVX512F) OR AVX10.1 | Shift quadwords in xmm2 right by amount specified in xmm3/m128 while shifting in 0s using writemask k1. |
| `EVEX.256.66.0F.W1 D3 /r`    | `VPSRLQ ymm1 {k1}{z}, ymm2, xmm3/m128`         | (AVX512VL AND AVX512F) OR AVX10.1 | Shift quadwords in ymm2 right by amount specified in xmm3/m128 while shifting in 0s using writemask k1. |
| `EVEX.512.66.0F.W1 D3 /r`    | `VPSRLQ zmm1 {k1}{z}, zmm2, xmm3/m128`         | AVX512F OR AVX10.1                | Shift quadwords in zmm2 right by amount specified in xmm3/m128 while shifting in 0s using writemask k1. |
| `EVEX.128.66.0F.W1 73 /2 ib` | `VPSRLQ xmm1 {k1}{z}, xmm2/m128/m64bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift quadwords in xmm2/m128/m64bcst right by imm8 while shifting in 0s using writemask k1.             |
| `EVEX.256.66.0F.W1 73 /2 ib` | `VPSRLQ ymm1 {k1}{z}, ymm2/m256/m64bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift quadwords in ymm2/m256/m64bcst right by imm8 while shifting in 0s using writemask k1.             |
| `EVEX.512.66.0F.W1 73 /2 ib` | `VPSRLQ zmm1 {k1}{z}, zmm2/m512/m64bcst, imm8` | AVX512F OR AVX10.1                | Shift quadwords in zmm2/m512/m64bcst right by imm8 while shifting in 0s using writemask k1.             |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Shift quadwords", give the rest.

One count shifts every quadword; it comes from `imm8` or from the low quadword of `xmm3`. For the
AVX2 forms `vpsrlq ymm1, ymm2, 4` and `vpsrlq ymm1, ymm2, 64`, quadword 0 on the right, in hex:

```
ymm2       00000000000000f0 ffffffffffffffff 8000000000000001 123456789abcdef0
          --------------------------------------------------------------------
count 4    000000000000000f 0fffffffffffffff 0800000000000000 0123456789abcdef
          --------------------------------------------------------------------
count 64   0000000000000000 0000000000000000 0000000000000000 0000000000000000
```

A shift by 4 moves each quadword one hex digit right and brings in a 0 digit at the top,
whatever the sign. A count above 63 clears every quadword.

## Related

- [`psrlq`](psrlq.md) -- the legacy MMX and SSE2 form.
- [`vpsrlw`](vpsrlw.md), [`vpsrld`](vpsrld.md) -- the word and doubleword forms.
- [`vpsraq`](vpsraq.md) -- shifts right, shifting in sign bits.
- [`vpsllq`](vpsllq.md) -- shifts left.
- [`vpsrldq`](vpsrldq.md) -- shifts the whole double quadword right by bytes.
