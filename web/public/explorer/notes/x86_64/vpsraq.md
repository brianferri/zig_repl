# `vpsraq` -- E**V**EX-Encoded **P**acked **S**hift **R**ight **A**rithmetic of **Q**uadwords

[PSRAW/PSRAD/PSRAQ -- Shift Packed Data Right Arithmetic](sdm/psraw.md)

## Opcodes

| Opcode                       | Instruction                                    | CPUID                             | Description                                                                                                    |
| ---------------------------- | ---------------------------------------------- | --------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| `EVEX.128.66.0F.W1 E2 /r`    | `VPSRAQ xmm1 {k1}{z}, xmm2, xmm3/m128`         | (AVX512VL AND AVX512F) OR AVX10.1 | Shift quadwords in xmm2 right by amount specified in xmm3/m128 while shifting in sign bits using writemask k1. |
| `EVEX.256.66.0F.W1 E2 /r`    | `VPSRAQ ymm1 {k1}{z}, ymm2, xmm3/m128`         | (AVX512VL AND AVX512F) OR AVX10.1 | Shift quadwords in ymm2 right by amount specified in xmm3/m128 while shifting in sign bits using writemask k1. |
| `EVEX.512.66.0F.W1 E2 /r`    | `VPSRAQ zmm1 {k1}{z}, zmm2, xmm3/m128`         | AVX512F OR AVX10.1                | Shift quadwords in zmm2 right by amount specified in xmm3/m128 while shifting in sign bits using writemask k1. |
| `EVEX.128.66.0F.W1 72 /4 ib` | `VPSRAQ xmm1 {k1}{z}, xmm2/m128/m64bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift quadwords in xmm2/m128/m64bcst right by imm8 while shifting in sign bits using writemask k1.             |
| `EVEX.256.66.0F.W1 72 /4 ib` | `VPSRAQ ymm1 {k1}{z}, ymm2/m256/m64bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift quadwords in ymm2/m256/m64bcst right by imm8 while shifting in sign bits using writemask k1.             |
| `EVEX.512.66.0F.W1 72 /4 ib` | `VPSRAQ zmm1 {k1}{z}, zmm2/m512/m64bcst, imm8` | AVX512F OR AVX10.1                | Shift quadwords in zmm2/m512/m64bcst right by imm8 while shifting in sign bits using writemask k1.             |

The SDM lists only EVEX forms of this mnemonic, so it needs AVX-512 or AVX10.1.

The entry calls these forms "EVEX encoded versions", and the SDM says AVX-512 instructions "are
encoded using a new prefix (called EVEX)" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2A, section 2.7,
page 2-36). The heading marks the `V` of EVEX: the SDM states the "v" prefix only for VEX ("If the
VEX prefix is present all the operands are valid and the mnemonic is usually prefixed with a "v"",
Volume 2D, section A.2.4.4, page A-5) and doesn't spell out where the `v` of an EVEX-only mnemonic
comes from. The entry title and the rows' description, "Shift quadwords", give the rest.

One count shifts every quadword; it comes from `imm8` or from the low quadword of `xmm3`. For
`vpsraq xmm1, xmm2, 4` and `vpsraq xmm1, xmm2, 64`, quadword 0 on the right, in hex:

```
xmm2       8000000000000001 123456789abcdef0
          ----------------------------------
count 4    f800000000000000 0123456789abcdef
          ----------------------------------
count 64   ffffffffffffffff 0000000000000000
```

The vacated bits copy the sign bit, so the negative quadword 1 fills with f digits. A count above
63 is treated as 64, which leaves every quadword all sign bits.

## Related

- [`vpsraw`](vpsraw.md), [`vpsrad`](vpsrad.md) -- the word and doubleword forms.
- [`vpsrlq`](vpsrlq.md) -- shifts right, shifting in 0s.
- [`vpsllq`](vpsllq.md) -- shifts left.
