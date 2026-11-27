# `vpcmpeqw` -- **V**EX-Encoded **P**acked **C**o**mp**are for **Eq**ual of **W**ords

[PCMPEQB/PCMPEQW/PCMPEQD -- Compare Packed Data for Equal](sdm/pcmpeqb.md)

## Opcodes

| Opcode                     | Instruction                          | CPUID                              | Description                                                                                                                                                       |
| -------------------------- | ------------------------------------ | ---------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 75 /r`  | `VPCMPEQW xmm1, xmm2, xmm3/m128`     | AVX                                | Compare packed words in xmm3/m128 and xmm2 for equality.                                                                                                          |
| `VEX.256.66.0F.WIG 75 /r`  | `VPCMPEQW ymm1, ymm2, ymm3 /m256`    | AVX2                               | Compare packed words in ymm3/m256 and ymm2 for equality.                                                                                                          |
| `EVEX.128.66.0F.WIG 75 /r` | `VPCMPEQW k1 {k2}, xmm2, xmm3 /m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compare packed words in xmm3/m128 and xmm2 for equality and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |
| `EVEX.256.66.0F.WIG 75 /r` | `VPCMPEQW k1 {k2}, ymm2, ymm3 /m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compare packed words in ymm3/m256 and ymm2 for equality and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |
| `EVEX.512.66.0F.WIG 75 /r` | `VPCMPEQW k1 {k2}, zmm2, zmm3 /m512` | AVX512BW OR AVX10.1                | Compare packed words in zmm3/m512 and zmm2 for equality and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |

The entry title names the instruction ("Compare Packed Data for Equal", reordered here to follow the
letters), and the `V` in front stands for its VEX prefix: "If the VEX prefix is present all the
operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `W` comes from the entry's Description: "the (V)PCMPEQW instruction compares
the corresponding words in the destination and source operands".

For `vpcmpeqw xmm1, xmm2, xmm3`, word 0 on the right, in hex:

```
xmm2   abcd 00ff 0000 1234 ffff 7fff 0001 8000
xmm3   abcd 00ff 0001 1234 0000 7fff 8000 0001
      ----------------------------------------
xmm1   ffff ffff 0000 ffff 0000 ffff 0000 0000
```

Each equal pair gives a word of all ones (FFFFH) and each unequal pair a word of zeros.

## Related

- [`pcmpeqw`](pcmpeqw.md) -- the legacy form.
- [`vpcmpeqb`](vpcmpeqb.md), [`vpcmpeqd`](vpcmpeqd.md), [`vpcmpeqq`](vpcmpeqq.md) -- compare other
  element sizes.
- [`vpcmpgtw`](vpcmpgtw.md) -- compares signed words for greater than.
