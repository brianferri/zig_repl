# `vpcmpgtd` -- **V**EX-Encoded **P**acked **C**o**mp**are for **G**reater **T**han of Signed **D**oubleword Integers

[PCMPGTB/PCMPGTW/PCMPGTD -- Compare Packed Signed Integers for Greater Than](sdm/pcmpgtb.md)

## Opcodes

| Opcode                    | Instruction                                 | CPUID                             | Description                                                                                                                                                                             |
| ------------------------- | ------------------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 66 /r` | `VPCMPGTD xmm1, xmm2, xmm3/m128`            | AVX                               | Compare packed signed doubleword integers in xmm2 and xmm3/m128 for greater than.                                                                                                       |
| `VEX.256.66.0F.WIG 66 /r` | `VPCMPGTD ymm1, ymm2, ymm3/m256`            | AVX2                              | Compare packed signed doubleword integers in ymm2 and ymm3/m256 for greater than.                                                                                                       |
| `EVEX.128.66.0F.W0 66 /r` | `VPCMPGTD k1 {k2}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Compare Greater between int32 vector xmm2 and int32 vector xmm3/m128/m32bcst, and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |
| `EVEX.256.66.0F.W0 66 /r` | `VPCMPGTD k1 {k2}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Compare Greater between int32 vector ymm2 and int32 vector ymm3/m256/m32bcst, and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |
| `EVEX.512.66.0F.W0 66 /r` | `VPCMPGTD k1 {k2}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Compare Greater between int32 elements in zmm2 and zmm3/m512/m32bcst, and set destination k1 according to the comparison results under writemask. k2.                                   |

The entry title names the instruction ("Compare Packed Signed Integers for Greater Than", reordered
here to follow the letters), and the `V` in front stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `D` comes from the rows' description: "Compare packed signed doubleword
integers".

For the AVX2 form `vpcmpgtd ymm1, ymm2, ymm3`, doubleword 0 on the right, in hex; a result
doubleword is all ones where the doubleword of `ymm2` is greater:

```
ymm2   00000005 000000ff 00000000 12345678 ffffffff 7fffffff 00000001 80000000
ymm3   00000004 000000ff 00000001 12345678 00000000 7fffffff 80000000 00000001
      ------------------------------------------------------------------------
ymm1   ffffffff 00000000 00000000 00000000 00000000 00000000 ffffffff 00000000
```

The doublewords are signed: 80000000 is the most negative value and ffffffff is -1, so doubleword
0 and doubleword 3 are false.

## Related

- [`pcmpgtd`](pcmpgtd.md) -- the legacy form.
- [`vpcmpgtb`](vpcmpgtb.md), [`vpcmpgtw`](vpcmpgtw.md), [`vpcmpgtq`](vpcmpgtq.md) -- compare other
  element sizes.
- [`vpcmpeqd`](vpcmpeqd.md) -- compares doublewords for equality.
