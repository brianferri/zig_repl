# `vpunpckhbw` -- **V**EX-Encoded **Unp**a**ck** **H**igh Data, **B**ytes to **W**ords

[PUNPCKHBW/PUNPCKHWD/PUNPCKHDQ/PUNPCKHQDQ -- Unpack High Data](sdm/punpckhbw.md)

## Opcodes

| Opcode                     | Instruction                                | CPUID                              | Description                                                                                 |
| -------------------------- | ------------------------------------------ | ---------------------------------- | ------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 68/r`   | `VPUNPCKHBW xmm1,xmm2, xmm3/m128`          | AVX                                | Interleave high-order bytes from xmm2 and xmm3/m128 into xmm1.                              |
| `VEX.256.66.0F.WIG 68 /r`  | `VPUNPCKHBW ymm1, ymm2, ymm3/m256`         | AVX2                               | Interleave high-order bytes from ymm2 and ymm3/m256 into ymm1 register.                     |
| `EVEX.128.66.0F.WIG 68 /r` | `VPUNPCKHBW xmm1 {k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Interleave high-order bytes from xmm2 and xmm3/m128 into xmm1 register using k1 write mask. |
| `EVEX.256.66.0F.WIG 68 /r` | `VPUNPCKHBW ymm1 {k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Interleave high-order bytes from ymm2 and ymm3/m256 into ymm1 register using k1 write mask. |
| `EVEX.512.66.0F.WIG 68/r`  | `VPUNPCKHBW zmm1 {k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Interleave high-order bytes from zmm2 and zmm3/m512 into zmm1 register.                     |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title gives "Unpack High Data", the entry's Description says these
instructions "can be used to convert bytes to words, words to doublewords, doublewords to quadwords,
and quadwords to double quadwords", and the SDM doesn't spell out the `P`.

With a zeroed second source, the Description says "the high-order bytes are zero extended (that
is, unpacked into unsigned word integers)".

For `vpunpckhbw ymm1, ymm2, ymm3`, byte 0 on the right, each 128-bit half interleaves the high 8
bytes of that half of `ymm2` and `ymm3`, the high 16 bytes first:

```
byte    31  30  29  28  27  26  25  24  23  22  21  20  19  18  17  16
ymm2   a31 a30 a29 a28 a27 a26 a25 a24 a23 a22 a21 a20 a19 a18 a17 a16
ymm3   b31 b30 b29 b28 b27 b26 b25 b24 b23 b22 b21 b20 b19 b18 b17 b16
      ----------------------------------------------------------------
ymm1   b31 a31 b30 a30 b29 a29 b28 a28 b27 a27 b26 a26 b25 a25 b24 a24

byte    15  14  13  12  11  10   9   8   7   6   5   4   3   2   1   0
ymm2   a15 a14 a13 a12 a11 a10  a9  a8  a7  a6  a5  a4  a3  a2  a1  a0
ymm3   b15 b14 b13 b12 b11 b10  b9  b8  b7  b6  b5  b4  b3  b2  b1  b0
      ----------------------------------------------------------------
ymm1   b15 a15 b14 a14 b13 a13 b12 a12 b11 a11 b10 a10  b9  a9  b8  a8
```

Bytes 16 to 23 and 0 to 7 of both inputs don't reach the result.

## Related

- [`punpckhbw`](punpckhbw.md) -- the legacy MMX and SSE2 form.
- [`vpunpcklbw`](vpunpcklbw.md) -- interleaves the low-order bytes.
- [`vpunpckhwd`](vpunpckhwd.md) -- interleaves the high-order words.
