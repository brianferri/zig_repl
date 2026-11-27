# `vpcmpgtq` -- **V**EX-Encoded **P**acked **C**o**mp**are for **G**reater **T**han of Signed **Q**words

[PCMPGTQ -- Compare Packed Data for Greater Than](sdm/pcmpgtq.md)

## Opcodes

| Opcode                      | Instruction                                 | CPUID                             | Description                                                                                                                                                                             |
| --------------------------- | ------------------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 37 /r` | `VPCMPGTQ xmm1, xmm2, xmm3/m128`            | AVX                               | Compare packed signed qwords in xmm2 and xmm3/m128 for greater than.                                                                                                                    |
| `VEX.256.66.0F38.WIG 37 /r` | `VPCMPGTQ ymm1, ymm2, ymm3/m256`            | AVX2                              | Compare packed signed qwords in ymm2 and ymm3/m256 for greater than.                                                                                                                    |
| `EVEX.128.66.0F38.W1 37 /r` | `VPCMPGTQ k1 {k2}, xmm2, xmm3/m128/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Compare Greater between int64 vector xmm2 and int64 vector xmm3/m128/m64bcst, and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |
| `EVEX.256.66.0F38.W1 37 /r` | `VPCMPGTQ k1 {k2}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Compare Greater between int64 vector ymm2 and int64 vector ymm3/m256/m64bcst, and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |
| `EVEX.512.66.0F38.W1 37 /r` | `VPCMPGTQ k1 {k2}, zmm2, zmm3/m512/m64bcst` | AVX512F OR AVX10.1                | Compare Greater between int64 vector zmm2 and int64 vector zmm3/m512/m64bcst, and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |

The entry title names the instruction ("Compare Packed Data for Greater Than", reordered here to
follow the letters), and the `V` in front stands for its VEX prefix: "If the VEX prefix is present
all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `Q` comes from the rows' description: "Compare packed signed qwords".

For the AVX2 form `vpcmpgtq ymm1, ymm2, ymm3`, quadword 0 on the right, in hex; a result
quadword is all ones where the quadword of `ymm2` is greater:

```
ymm2   123456789abcdef0 ffffffffffffffff 0000000000000001 8000000000000000
ymm3   123456789abcdef0 0000000000000000 8000000000000000 0000000000000001
      --------------------------------------------------------------------
ymm1   0000000000000000 0000000000000000 ffffffffffffffff 0000000000000000
```

The quadwords are signed: 8000000000000000 is the most negative value and ffffffffffffffff is
-1, so only quadword 1 is true.

## Related

- [`pcmpgtq`](pcmpgtq.md) -- the legacy SSE4.2 form.
- [`vpcmpgtb`](vpcmpgtb.md), [`vpcmpgtw`](vpcmpgtw.md), [`vpcmpgtd`](vpcmpgtd.md) -- compare
  narrower elements.
- [`vpcmpeqq`](vpcmpeqq.md) -- compares quadwords for equality.
