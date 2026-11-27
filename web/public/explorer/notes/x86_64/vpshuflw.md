# `vpshuflw` -- **V**EX-Encoded **P**acked **Shuf**fle of **L**ow **W**ords

[PSHUFLW -- Shuffle Packed Low Words](sdm/pshuflw.md)

## Opcodes

| Opcode                        | Instruction                              | CPUID                              | Description                                                                                                        |
| ----------------------------- | ---------------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.F2.0F.WIG 70 /r ib`  | `VPSHUFLW xmm1, xmm2/m128, imm8`         | AVX                                | Shuffle the low words in xmm2/m128 based on the encoding in imm8 and store the result in xmm1.                     |
| `VEX.256.F2.0F.WIG 70 /r ib`  | `VPSHUFLW ymm1, ymm2/m256, imm8`         | AVX2                               | Shuffle the low words in ymm2/m256 based on the encoding in imm8 and store the result in ymm1.                     |
| `EVEX.128.F2.0F.WIG 70 /r ib` | `VPSHUFLW xmm1 {k1}{z}, xmm2/m128, imm8` | (AVX512VL AND AVX512BW) OR AVX10.1 | Shuffle the low words in xmm2/m128 based on the encoding in imm8 and store the result in xmm1 under write mask k1. |
| `EVEX.256.F2.0F.WIG 70 /r ib` | `VPSHUFLW ymm1 {k1}{z}, ymm2/m256, imm8` | (AVX512VL AND AVX512BW) OR AVX10.1 | Shuffle the low words in ymm2/m256 based on the encoding in imm8 and store the result in ymm1 under write mask k1. |
| `EVEX.512.F2.0F.WIG 70 /r ib` | `VPSHUFLW zmm1 {k1}{z}, zmm2/m512, imm8` | AVX512BW OR AVX10.1                | Shuffle the low words in zmm2/m512 based on the encoding in imm8 and store the result in zmm1 under write mask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vpshuflw ymm1, ymm2, 0xe1`, word 0 on the right, each 128-bit half shuffles its low four
words with the same fields of imm8 (binary 11 10 00 01) and copies its high quadword:

```
word    15  14  13  12  11  10   9   8   7   6   5   4   3   2   1   0
ymm2   a15 a14 a13 a12 a11 a10  a9  a8  a7  a6  a5  a4  a3  a2  a1  a0
imm8                    11  10  00  01                  11  10  00  01
      ----------------------------------------------------------------
ymm1   a15 a14 a13 a12 a11 a10  a8  a9  a7  a6  a5  a4  a3  a2  a0  a1
```

Field 00 names word 0 in the low half and word 8 in the high half.

## Related

- [`pshuflw`](pshuflw.md) -- the legacy SSE2 form.
- [`vpshufhw`](vpshufhw.md) -- shuffles the high words.
- [`vpshufd`](vpshufd.md) -- shuffles doublewords.
