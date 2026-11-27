# `vpshufd` -- **V**EX-Encoded **P**acked **Shuf**fle of **D**oublewords

[PSHUFD -- Shuffle Packed Doublewords](sdm/pshufd.md)

## Opcodes

| Opcode                       | Instruction                                     | CPUID                             | Description                                                                                                                 |
| ---------------------------- | ----------------------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 70 /r ib` | `VPSHUFD xmm1, xmm2/m128, imm8`                 | AVX                               | Shuffle the doublewords in xmm2/m128 based on the encoding in imm8 and store the result in xmm1.                            |
| `VEX.256.66.0F.WIG 70 /r ib` | `VPSHUFD ymm1, ymm2/m256, imm8`                 | AVX2                              | Shuffle the doublewords in ymm2/m256 based on the encoding in imm8 and store the result in ymm1.                            |
| `EVEX.128.66.0F.W0 70 /r ib` | `VPSHUFD xmm1 {k1}{z}, xmm2/m128/m32bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Shuffle the doublewords in xmm2/m128/m32bcst based on the encoding in imm8 and store the result in xmm1 using writemask k1. |
| `EVEX.256.66.0F.W0 70 /r ib` | `VPSHUFD ymm1 {k1}{z}, ymm2/m256/m32bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Shuffle the doublewords in ymm2/m256/m32bcst based on the encoding in imm8 and store the result in ymm1 using writemask k1. |
| `EVEX.512.66.0F.W0 70 /r ib` | `VPSHUFD zmm1 {k1}{z}, zmm2/m512/m32bcst, imm8` | AVX512F OR AVX10.1                | Shuffle the doublewords in zmm2/m512/m32bcst based on the encoding in imm8 and store the result in zmm1 using writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vpshufd ymm1, ymm2, 0x1b`, dword 0 on the right, each 128-bit half shuffles its own four
dwords with the same fields of imm8 (binary 00 01 10 11):

```
dword            7     6     5     4     3     2     1     0
ymm2            a7    a6    a5    a4    a3    a2    a1    a0
imm8            00    01    10    11    00    01    10    11
            ------------------------------------------------
ymm1            a4    a5    a6    a7    a0    a1    a2    a3
```

Field 00 picks dword 0 of its own half: a0 in the low half and a4 in the high half.

## Related

- [`pshufd`](pshufd.md) -- the legacy SSE2 form.
- [`vpshufhw`](vpshufhw.md), [`vpshuflw`](vpshuflw.md) -- shuffle the high or low words.
- [`vpshufb`](vpshufb.md) -- shuffles bytes by the contents of a register.
- [`vshufps`](vshufps.md) -- shuffles single precision values from two sources.
