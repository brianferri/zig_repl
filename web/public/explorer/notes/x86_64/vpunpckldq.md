# `vpunpckldq` -- **V**EX-Encoded **Unp**a**ck** **L**ow Data, **D**oublewords to **Q**uadwords

[PUNPCKLBW/PUNPCKLWD/PUNPCKLDQ/PUNPCKLQDQ -- Unpack Low Data](sdm/punpcklbw.md)

## Opcodes

| Opcode                    | Instruction                                        | CPUID                             | Description                                                                                                   |
| ------------------------- | -------------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 62/r`  | `VPUNPCKLDQ xmm1, xmm2, xmm3/m128`                 | AVX                               | Interleave low-order doublewords from xmm2 and xmm3/m128 into xmm1.                                           |
| `VEX.256.66.0F.WIG 62 /r` | `VPUNPCKLDQ ymm1, ymm2, ymm3/m256`                 | AVX2                              | Interleave low-order doublewords from ymm2 and ymm3/m256 into ymm1 register.                                  |
| `EVEX.128.66.0F.W0 62 /r` | `VPUNPCKLDQ xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Interleave low-order doublewords from xmm2 and xmm3/m128/m32bcst into xmm1 register subject to write mask k1. |
| `EVEX.256.66.0F.W0 62 /r` | `VPUNPCKLDQ ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Interleave low-order doublewords from ymm2 and ymm3/m256/m32bcst into ymm1 register subject to write mask k1. |
| `EVEX.512.66.0F.W0 62 /r` | `VPUNPCKLDQ zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Interleave low-order doublewords from zmm2 and zmm3/m512/m32bcst into zmm1 register subject to write mask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title gives "Unpack Low Data", the entry's Description says these
instructions "can be used to convert bytes to words, words to doublewords, doublewords to quadwords,
and quadwords to double quadwords", and the SDM doesn't spell out the `P`.

For `vpunpckldq ymm1, ymm2, ymm3`, dword 0 on the right, each 128-bit half interleaves the low 2
doublewords of that half of `ymm2` and `ymm3`:

```
dword            7     6     5     4     3     2     1     0
ymm2            a7    a6    a5    a4    a3    a2    a1    a0
ymm3            b7    b6    b5    b4    b3    b2    b1    b0
            ------------------------------------------------
ymm1            b5    a5    b4    a4    b1    a1    b0    a0
```

The high half of the result takes dwords 4 and 5, and the low half dwords 0 and 1.

## Related

- [`punpckldq`](punpckldq.md) -- the legacy MMX and SSE2 form.
- [`vpunpckhdq`](vpunpckhdq.md) -- interleaves the high-order doublewords.
- [`vpunpcklwd`](vpunpcklwd.md), [`vpunpcklqdq`](vpunpcklqdq.md) -- interleave the low-order
  words or quadwords.
- [`vunpcklps`](vunpcklps.md) -- interleaves the low single precision values.
