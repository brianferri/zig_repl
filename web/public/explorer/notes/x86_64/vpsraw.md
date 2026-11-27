# `vpsraw` -- **V**EX-Encoded **P**acked **S**hift **R**ight **A**rithmetic of **W**ords

[PSRAW/PSRAD/PSRAQ -- Shift Packed Data Right Arithmetic](sdm/psraw.md)

## Opcodes

| Opcode                        | Instruction                            | CPUID                              | Description                                                                                                |
| ----------------------------- | -------------------------------------- | ---------------------------------- | ---------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG E1 /r`     | `VPSRAW xmm1, xmm2, xmm3/m128`         | AVX                                | Shift words in xmm2 right by amount specified in xmm3/m128 while shifting in sign bits.                    |
| `VEX.128.66.0F.WIG 71 /4 ib`  | `VPSRAW xmm1, xmm2, imm8`              | AVX                                | Shift words in xmm2 right by imm8 while shifting in sign bits.                                             |
| `VEX.256.66.0F.WIG E1 /r`     | `VPSRAW ymm1, ymm2, xmm3/m128`         | AVX2                               | Shift words in ymm2 right by amount specified in xmm3/m128 while shifting in sign bits.                    |
| `VEX.256.66.0F.WIG 71 /4 ib`  | `VPSRAW ymm1, ymm2, imm8`              | AVX2                               | Shift words in ymm2 right by imm8 while shifting in sign bits.                                             |
| `EVEX.128.66.0F.WIG E1 /r`    | `VPSRAW xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Shift words in xmm2 right by amount specified in xmm3/m128 while shifting in sign bits using writemask k1. |
| `EVEX.256.66.0F.WIG E1 /r`    | `VPSRAW ymm1 {k1}{z}, ymm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Shift words in ymm2 right by amount specified in xmm3/m128 while shifting in sign bits using writemask k1. |
| `EVEX.512.66.0F.WIG E1 /r`    | `VPSRAW zmm1 {k1}{z}, zmm2, xmm3/m128` | AVX512BW OR AVX10.1                | Shift words in zmm2 right by amount specified in xmm3/m128 while shifting in sign bits using writemask k1. |
| `EVEX.128.66.0F.WIG 71 /4 ib` | `VPSRAW xmm1 {k1}{z}, xmm2/m128, imm8` | (AVX512VL AND AVX512BW)OR AVX10.1  | Shift words in xmm2/m128 right by imm8 while shifting in sign bits using writemask k1.                     |
| `EVEX.256.66.0F.WIG 71 /4 ib` | `VPSRAW ymm1 {k1}{z}, ymm2/m256, imm8` | (AVX512VL AND AVX512BW) OR AVX10.1 | Shift words in ymm2/m256 right by imm8 while shifting in sign bits using writemask k1.                     |
| `EVEX.512.66.0F.WIG 71 /4 ib` | `VPSRAW zmm1 {k1}{z}, zmm2/m512, imm8` | AVX512BW OR AVX10.1                | Shift words in zmm2/m512 right by imm8 while shifting in sign bits using writemask k1.                     |

The SDM marks the CPUID cell of the `EVEX.128.66.0F.WIG 71 /4 ib` row with a footnote 2, and the
entry's notes list only footnote 1.

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Shift words", give the rest.

One count shifts every word; it comes from `imm8` or from the low quadword of `xmm3`. For
`vpsraw xmm1, xmm2, 4` and `vpsraw xmm1, xmm2, 16`, word 0 on the right, in hex:

```
xmm2       8000 abcd 0001 7fff 00f0 ffff 8001 1234
          ----------------------------------------
count 4    f800 fabc 0000 07ff 000f ffff f800 0123
          ----------------------------------------
count 16   ffff ffff 0000 0000 0000 ffff ffff 0000
```

The vacated bits copy the sign bit: 8001 becomes f800 where [`vpsrlw`](vpsrlw.md) gives 0800. A
count above 15 is treated as 16, which leaves every word all sign bits: ffff for a negative word,
0000 for the others.

## Related

- [`psraw`](psraw.md) -- the legacy MMX and SSE2 form.
- [`vpsrad`](vpsrad.md), [`vpsraq`](vpsraq.md) -- the doubleword and quadword forms.
- [`vpsrlw`](vpsrlw.md) -- shifts right, shifting in 0s.
- [`vpsllw`](vpsllw.md) -- shifts left.
