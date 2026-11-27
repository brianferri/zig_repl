# `vpcmpeqd` -- **V**EX-Encoded **P**acked **C**o**mp**are for **Eq**ual of **D**oublewords

[PCMPEQB/PCMPEQW/PCMPEQD -- Compare Packed Data for Equal](sdm/pcmpeqb.md)

## Opcodes

| Opcode                    | Instruction                                 | CPUID                             | Description                                                                                                                                                                           |
| ------------------------- | ------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 76 /r` | `VPCMPEQD xmm1, xmm2, xmm3/m128`            | AVX                               | Compare packed doublewords in xmm3/m128 and xmm2 for equality.                                                                                                                        |
| `VEX.256.66.0F.WIG 76 /r` | `VPCMPEQD ymm1, ymm2, ymm3 /m256`           | AVX2                              | Compare packed doublewords in ymm3/m256 and ymm2 for equality.                                                                                                                        |
| `EVEX.128.66.0F.W0 76 /r` | `VPCMPEQD k1 {k2}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Compare Equal between int32 vector xmm2 and int32 vector xmm3/m128/m32bcst, and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |
| `EVEX.256.66.0F.W0 76 /r` | `VPCMPEQD k1 {k2}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Compare Equal between int32 vector ymm2 and int32 vector ymm3/m256/m32bcst, and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |
| `EVEX.512.66.0F.W0 76 /r` | `VPCMPEQD k1 {k2}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Compare Equal between int32 vectors in zmm2 and zmm3/m512/m32bcst, and set destination k1 according to the comparison results under writemask k2.                                     |

The entry title names the instruction ("Compare Packed Data for Equal", reordered here to follow the
letters), and the `V` in front stands for its VEX prefix: "If the VEX prefix is present all the
operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `D` comes from the entry's Description: "the (V)PCMPEQD instruction compares
the corresponding doublewords in the destination and source operands".

For the AVX2 form `vpcmpeqd ymm1, ymm2, ymm3`, doubleword 0 on the right, in hex:

```
ymm2   00000005 000000ff 00000000 12345678 ffffffff 7fffffff 00000001 80000000
ymm3   00000004 000000ff 00000001 12345678 00000000 7fffffff 80000000 00000001
      ------------------------------------------------------------------------
ymm1   00000000 ffffffff 00000000 ffffffff 00000000 ffffffff 00000000 00000000
```

Each equal pair gives a doubleword of all ones and each unequal pair a doubleword of zeros.

## Related

- [`pcmpeqd`](pcmpeqd.md) -- the legacy form.
- [`vpcmpeqb`](vpcmpeqb.md), [`vpcmpeqw`](vpcmpeqw.md), [`vpcmpeqq`](vpcmpeqq.md) -- compare other
  element sizes.
- [`vpcmpgtd`](vpcmpgtd.md) -- compares signed doublewords for greater than.
