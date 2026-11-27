# `vpunpckhwd` -- **V**EX-Encoded **Unp**a**ck** **H**igh Data, **W**ords to **D**oublewords

[PUNPCKHBW/PUNPCKHWD/PUNPCKHDQ/PUNPCKHQDQ -- Unpack High Data](sdm/punpckhbw.md)

## Opcodes

| Opcode                     | Instruction                                | CPUID                              | Description                                                                                 |
| -------------------------- | ------------------------------------------ | ---------------------------------- | ------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 69/r`   | `VPUNPCKHWD xmm1,xmm2, xmm3/m128`          | AVX                                | Interleave high-order words from xmm2 and xmm3/m128 into xmm1.                              |
| `VEX.256.66.0F.WIG 69 /r`  | `VPUNPCKHWD ymm1, ymm2, ymm3/m256`         | AVX2                               | Interleave high-order words from ymm2 and ymm3/m256 into ymm1 register.                     |
| `EVEX.128.66.0F.WIG 69 /r` | `VPUNPCKHWD xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Interleave high-order words from xmm2 and xmm3/m128 into xmm1 register using k1 write mask. |
| `EVEX.256.66.0F.WIG 69 /r` | `VPUNPCKHWD ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Interleave high-order words from ymm2 and ymm3/m256 into ymm1 register using k1 write mask. |
| `EVEX.512.66.0F.WIG 69/r`  | `VPUNPCKHWD zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Interleave high-order words from zmm2 and zmm3/m512 into zmm1 register.                     |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title gives "Unpack High Data", the entry's Description says these
instructions "can be used to convert bytes to words, words to doublewords, doublewords to quadwords,
and quadwords to double quadwords", and the SDM doesn't spell out the `P`.

For `vpunpckhwd ymm1, ymm2, ymm3`, word 0 on the right, each 128-bit half interleaves the high 4
words of that half of `ymm2` and `ymm3`:

```
word    15  14  13  12  11  10   9   8   7   6   5   4   3   2   1   0
ymm2   a15 a14 a13 a12 a11 a10  a9  a8  a7  a6  a5  a4  a3  a2  a1  a0
ymm3   b15 b14 b13 b12 b11 b10  b9  b8  b7  b6  b5  b4  b3  b2  b1  b0
      ----------------------------------------------------------------
ymm1   b15 a15 b14 a14 b13 a13 b12 a12  b7  a7  b6  a6  b5  a5  b4  a4
```

The high half of the result takes words 12 to 15, and the low half words 4 to 7.

## Related

- [`punpckhwd`](punpckhwd.md) -- the legacy MMX and SSE2 form.
- [`vpunpcklwd`](vpunpcklwd.md) -- interleaves the low-order words.
- [`vpunpckhbw`](vpunpckhbw.md), [`vpunpckhdq`](vpunpckhdq.md) -- interleave the high-order
  bytes or doublewords.
