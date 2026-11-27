# `vpunpcklqdq` -- **V**EX-Encoded **Unp**a**ck** **L**ow Data, **Q**uadwords to **D**ouble **Q**uadwords

[PUNPCKLBW/PUNPCKLWD/PUNPCKLDQ/PUNPCKLQDQ -- Unpack Low Data](sdm/punpcklbw.md)

## Opcodes

| Opcode                    | Instruction                                         | CPUID                             | Description                                                                                                |
| ------------------------- | --------------------------------------------------- | --------------------------------- | ---------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 6C/r`  | `VPUNPCKLQDQ xmm1, xmm2, xmm3/m128`                 | AVX                               | Interleave low-order quadword from xmm2 and xmm3/m128 into xmm1 register.                                  |
| `VEX.256.66.0F.WIG 6C /r` | `VPUNPCKLQDQ ymm1, ymm2, ymm3/m256`                 | AVX2                              | Interleave low-order quadword from ymm2 and ymm3/m256 into ymm1 register.                                  |
| `EVEX.128.66.0F.W1 6C /r` | `VPUNPCKLQDQ xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Interleave low-order quadword from zmm2 and zmm3/m512/m64bcst into zmm1 register subject to write mask k1. |
| `EVEX.256.66.0F.W1 6C /r` | `VPUNPCKLQDQ ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Interleave low-order quadword from ymm2 and ymm3/m256/m64bcst into ymm1 register subject to write mask k1. |
| `EVEX.512.66.0F.W1 6C /r` | `VPUNPCKLQDQ zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst` | AVX512F OR AVX10.1                | Interleave low-order quadword from zmm2 and zmm3/m512/m64bcst into zmm1 register subject to write mask k1. |

The `EVEX.128` row's description names zmm registers; that is the SDM's text.

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title gives "Unpack Low Data", the entry's Description says these
instructions "can be used to convert bytes to words, words to doublewords, doublewords to quadwords,
and quadwords to double quadwords", and the SDM doesn't spell out the `P`.

For `vpunpcklqdq ymm1, ymm2, ymm3`, quadword 0 on the right, each 128-bit half takes the low
quadword of that half of `ymm2`, then of `ymm3`:

```
qword            3     2     1     0
ymm2            a3    a2    a1    a0
ymm3            b3    b2    b1    b0
            ------------------------
ymm1            b2    a2    b0    a0
```

## Related

- [`punpcklqdq`](punpcklqdq.md) -- the legacy SSE2 form.
- [`vpunpckhqdq`](vpunpckhqdq.md) -- interleaves the high-order quadwords.
- [`vpunpckldq`](vpunpckldq.md) -- interleaves the low-order doublewords.
- [`vunpcklpd`](vunpcklpd.md) -- interleaves the low double precision values.
