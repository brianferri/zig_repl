# `vpalignr` -- **V**EX-Encoded **P**acked **Align** **R**ight

[PALIGNR -- Packed Align Right](sdm/palignr.md)

## Opcodes

| Opcode                          | Instruction                                    | CPUID                              | Description                                                                                                                                                                                                                                            |
| ------------------------------- | ---------------------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F3A.WIG 0F /r ib`  | `VPALIGNR xmm1, xmm2, xmm3/m128, imm8`         | AVX                                | Concatenate xmm2 and xmm3/m128, extract byte aligned result shifted to the right by constant value in imm8 and result is stored in xmm1.                                                                                                               |
| `VEX.256.66.0F3A.WIG 0F /r ib`  | `VPALIGNR ymm1, ymm2, ymm3/m256, imm8`         | AVX2                               | Concatenate pairs of 16 bytes in ymm2 and ymm3/m256 into 32-byte intermediate result, extract byte-aligned, 16-byte result shifted to the right by constant values in imm8 from each intermediate result, and two 16-byte results are stored in ymm1.  |
| `EVEX.128.66.0F3A.WIG 0F /r ib` | `VPALIGNR xmm1 {k1}{z}, xmm2, xmm3/m128, imm8` | (AVX512VL AND AVX512BW) OR AVX10.1 | Concatenate xmm2 and xmm3/m128 into a 32-byte intermediate result, extract byte aligned result shifted to the right by constant value in imm8 and result is stored in xmm1.                                                                            |
| `EVEX.256.66.0F3A.WIG 0F /r ib` | `VPALIGNR ymm1 {k1}{z}, ymm2, ymm3/m256, imm8` | (AVX512VL AND AVX512BW) OR AVX10.1 | Concatenate pairs of 16 bytes in ymm2 and ymm3/m256 into 32-byte intermediate result, extract byte-aligned, 16-byte result shifted to the right by constant values in imm8 from each intermediate result, and two 16-byte results are stored in ymm1.  |
| `EVEX.512.66.0F3A.WIG 0F /r ib` | `VPALIGNR zmm1 {k1}{z}, zmm2, zmm3/m512, imm8` | AVX512BW OR AVX10.1                | Concatenate pairs of 16 bytes in zmm2 and zmm3/m512 into 32-byte intermediate result, extract byte-aligned, 16-byte result shifted to the right by constant values in imm8 from each intermediate result, and four 16-byte results are stored in zmm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vpalignr ymm1, ymm2, ymm3, 5`, byte 0 on the right, each 128-bit half of `ymm2` goes above
the same half of `ymm3`, and the 32 bytes shift right by 5, the high 16 bytes first:

```
byte    31  30  29  28  27  26  25  24  23  22  21  20  19  18  17  16
ymm2   a31 a30 a29 a28 a27 a26 a25 a24 a23 a22 a21 a20 a19 a18 a17 a16
ymm3   b31 b30 b29 b28 b27 b26 b25 b24 b23 b22 b21 b20 b19 b18 b17 b16
      ----------------------------------------------------------------
ymm1   a20 a19 a18 a17 a16 b31 b30 b29 b28 b27 b26 b25 b24 b23 b22 b21

byte    15  14  13  12  11  10   9   8   7   6   5   4   3   2   1   0
ymm2   a15 a14 a13 a12 a11 a10  a9  a8  a7  a6  a5  a4  a3  a2  a1  a0
ymm3   b15 b14 b13 b12 b11 b10  b9  b8  b7  b6  b5  b4  b3  b2  b1  b0
      ----------------------------------------------------------------
ymm1    a4  a3  a2  a1  a0 b15 b14 b13 b12 b11 b10  b9  b8  b7  b6  b5
```

The high half of the result takes a16 to a20, the bottom of the high half of `ymm2`; bytes stay
in their own half.

## Related

- [`palignr`](palignr.md) -- the legacy SSSE3 form.
- [`vpsrldq`](vpsrldq.md) -- shifts one operand right by bytes.
