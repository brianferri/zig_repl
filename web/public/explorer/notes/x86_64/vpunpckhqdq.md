# `vpunpckhqdq` -- **V**EX-Encoded **Unp**a**ck** **H**igh Data, **Q**uadwords to **D**ouble **Q**uadwords

[PUNPCKHBW/PUNPCKHWD/PUNPCKHDQ/PUNPCKHQDQ -- Unpack High Data](sdm/punpckhbw.md)

## Opcodes

| Opcode                    | Instruction                                         | CPUID                             | Description                                                                                            |
| ------------------------- | --------------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F.WIG 6D/r`  | `VPUNPCKHQDQ xmm1, xmm2, xmm3/m128`                 | AVX                               | Interleave high-order quadword from xmm2 and xmm3/m128 into xmm1 register.                             |
| `VEX.256.66.0F.WIG 6D /r` | `VPUNPCKHQDQ ymm1, ymm2, ymm3/m256`                 | AVX2                              | Interleave high-order quadword from ymm2 and ymm3/m256 into ymm1 register.                             |
| `EVEX.128.66.0F.W1 6D /r` | `VPUNPCKHQDQ xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Interleave high-order quadword from xmm2 and xmm3/m128/m64bcst into xmm1 register using k1 write mask. |
| `EVEX.256.66.0F.W1 6D /r` | `VPUNPCKHQDQ ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Interleave high-order quadword from ymm2 and ymm3/m256/m64bcst into ymm1 register using k1 write mask. |
| `EVEX.512.66.0F.W1 6D /r` | `VPUNPCKHQDQ zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst` | AVX512F OR AVX10.1                | Interleave high-order quadword from zmm2 and zmm3/m512/m64bcst into zmm1 register using k1 write mask. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title gives "Unpack High Data", the entry's Description says these
instructions "can be used to convert bytes to words, words to doublewords, doublewords to quadwords,
and quadwords to double quadwords", and the SDM doesn't spell out the `P`.

For `vpunpckhqdq ymm1, ymm2, ymm3`, quadword 0 on the right, each 128-bit half takes the high
quadword of that half of `ymm2`, then of `ymm3`:

```
qword            3     2     1     0
ymm2            a3    a2    a1    a0
ymm3            b3    b2    b1    b0
            ------------------------
ymm1            b3    a3    b1    a1
```

## Related

- [`punpckhqdq`](punpckhqdq.md) -- the legacy SSE2 form.
- [`vpunpcklqdq`](vpunpcklqdq.md) -- interleaves the low-order quadwords.
- [`vpunpckhdq`](vpunpckhdq.md) -- interleaves the high-order doublewords.
- [`vunpckhpd`](vunpckhpd.md) -- interleaves the high double precision values.
