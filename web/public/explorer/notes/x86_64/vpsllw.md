# `vpsllw` -- **V**EX-Encoded **P**acked **S**hift **L**eft **L**ogical of **W**ords

[PSLLW/PSLLD/PSLLQ -- Shift Packed Data Left Logical](sdm/psllw.md)

## Opcodes

| Opcode                        | Instruction                            | CPUID                              | Description                                                                                        |
| ----------------------------- | -------------------------------------- | ---------------------------------- | -------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG F1 /r`     | `VPSLLW xmm1, xmm2, xmm3/m128`         | AVX                                | Shift words in xmm2 left by amount specified in xmm3/m128 while shifting in 0s.                    |
| `VEX.128.66.0F.WIG 71 /6 ib`  | `VPSLLW xmm1, xmm2, imm8`              | AVX                                | Shift words in xmm2 left by imm8 while shifting in 0s.                                             |
| `VEX.256.66.0F.WIG F1 /r`     | `VPSLLW ymm1, ymm2, xmm3/m128`         | AVX2                               | Shift words in ymm2 left by amount specified in xmm3/m128 while shifting in 0s.                    |
| `VEX.256.66.0F.WIG 71 /6 ib`  | `VPSLLW ymm1, ymm2, imm8`              | AVX2                               | Shift words in ymm2 left by imm8 while shifting in 0s.                                             |
| `EVEX.128.66.0F.WIG F1 /r`    | `VPSLLW xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Shift words in xmm2 left by amount specified in xmm3/m128 while shifting in 0s using writemask k1. |
| `EVEX.256.66.0F.WIG F1 /r`    | `VPSLLW ymm1 {k1}{z}, ymm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Shift words in ymm2 left by amount specified in xmm3/m128 while shifting in 0s using writemask k1. |
| `EVEX.512.66.0F.WIG F1 /r`    | `VPSLLW zmm1 {k1}{z}, zmm2, xmm3/m128` | AVX512BW OR AVX10.1                | Shift words in zmm2 left by amount specified in xmm3/m128 while shifting in 0s using writemask k1. |
| `EVEX.128.66.0F.WIG 71 /6 ib` | `VPSLLW xmm1 {k1}{z}, xmm2/m128, imm8` | (AVX512VL AND AVX512BW) OR AVX10.1 | Shift words in xmm2/m128 left by imm8 while shifting in 0s using writemask k1.                     |
| `EVEX.256.66.0F.WIG 71 /6 ib` | `VPSLLW ymm1 {k1}{z}, ymm2/m256, imm8` | (AVX512VL AND AVX512BW) OR AVX10.1 | Shift words in ymm2/m256 left by imm8 while shifting in 0s using writemask k1.                     |
| `EVEX.512.66.0F.WIG 71 /6 ib` | `VPSLLW zmm1 {k1}{z}, zmm2/m512, imm8` | AVX512BW OR AVX10.1                | Shift words in zmm2/m512 left by imm8 while shifting in 0 using writemask k1.                      |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "Shift words", give the rest.

One count shifts every word; it comes from `imm8` or from the low quadword of `xmm3`. For
`vpsllw xmm1, xmm2, 4` and `vpsllw xmm1, xmm2, 16`, word 0 on the right, in hex:

```
xmm2       8000 abcd 0001 7fff 00f0 ffff 8001 1234
          ----------------------------------------
count 4    0000 bcd0 0010 fff0 0f00 fff0 0010 2340
          ----------------------------------------
count 16   0000 0000 0000 0000 0000 0000 0000 0000
```

A shift by 4 moves each word one hex digit left and drops the top digit. A count above 15 clears
every word.

## Related

- [`psllw`](psllw.md) -- the legacy MMX and SSE2 form.
- [`vpslld`](vpslld.md), [`vpsllq`](vpsllq.md) -- the doubleword and quadword forms.
- [`vpsrlw`](vpsrlw.md) -- shifts right, shifting in 0s.
- [`vpsraw`](vpsraw.md) -- shifts right, shifting in the sign bit.
