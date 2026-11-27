# `vpunpckhdq` -- **V**EX-Encoded **Unp**a**ck** **H**igh Data, **D**oublewords to **Q**uadwords

[PUNPCKHBW/PUNPCKHWD/PUNPCKHDQ/PUNPCKHQDQ -- Unpack High Data](sdm/punpckhbw.md)

## Opcodes

| Opcode                    | Instruction                                        | CPUID                             | Description                                                                                               |
| ------------------------- | -------------------------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 6A/r`  | `VPUNPCKHDQ xmm1, xmm2, xmm3/m128`                 | AVX                               | Interleave high-order doublewords from xmm2 and xmm3/m128 into xmm1.                                      |
| `VEX.256.66.0F.WIG 6A /r` | `VPUNPCKHDQ ymm1, ymm2, ymm3/m256`                 | AVX2                              | Interleave high-order doublewords from ymm2 and ymm3/m256 into ymm1 register.                             |
| `EVEX.128.66.0F.W0 6A /r` | `VPUNPCKHDQ xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Interleave high-order doublewords from xmm2 and xmm3/m128/m32bcst into xmm1 register using k1 write mask. |
| `EVEX.256.66.0F.W0 6A /r` | `VPUNPCKHDQ ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Interleave high-order doublewords from ymm2 and ymm3/m256/m32bcst into ymm1 register using k1 write mask. |
| `EVEX.512.66.0F.W0 6A /r` | `VPUNPCKHDQ zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Interleave high-order doublewords from zmm2 and zmm3/m512/m32bcst into zmm1 register using k1 write mask. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title gives "Unpack High Data", the entry's Description says these
instructions "can be used to convert bytes to words, words to doublewords, doublewords to quadwords,
and quadwords to double quadwords", and the SDM doesn't spell out the `P`.

For `vpunpckhdq ymm1, ymm2, ymm3`, dword 0 on the right, each 128-bit half interleaves the high 2
doublewords of that half of `ymm2` and `ymm3`:

```
dword            7     6     5     4     3     2     1     0
ymm2            a7    a6    a5    a4    a3    a2    a1    a0
ymm3            b7    b6    b5    b4    b3    b2    b1    b0
            ------------------------------------------------
ymm1            b7    a7    b6    a6    b3    a3    b2    a2
```

The high half of the result takes dwords 6 and 7, and the low half dwords 2 and 3.

## Related

- [`punpckhdq`](punpckhdq.md) -- the legacy MMX and SSE2 form.
- [`vpunpckldq`](vpunpckldq.md) -- interleaves the low-order doublewords.
- [`vpunpckhwd`](vpunpckhwd.md), [`vpunpckhqdq`](vpunpckhqdq.md) -- interleave the high-order
  words or quadwords.
- [`vunpckhps`](vunpckhps.md) -- interleaves the high single precision values.
