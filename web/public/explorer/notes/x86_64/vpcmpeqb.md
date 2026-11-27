# `vpcmpeqb` -- **V**EX-Encoded **P**acked **C**o**mp**are for **Eq**ual of **B**ytes

[PCMPEQB/PCMPEQW/PCMPEQD -- Compare Packed Data for Equal](sdm/pcmpeqb.md)

## Opcodes

| Opcode                     | Instruction                          | CPUID                              | Description                                                                                                                                                       |
| -------------------------- | ------------------------------------ | ---------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 74 /r`  | `VPCMPEQB xmm1, xmm2, xmm3/m128`     | AVX                                | Compare packed bytes in xmm3/m128 and xmm2 for equality.                                                                                                          |
| `VEX.256.66.0F.WIG 74 /r`  | `VPCMPEQB ymm1, ymm2, ymm3 /m256`    | AVX2                               | Compare packed bytes in ymm3/m256 and ymm2 for equality.                                                                                                          |
| `EVEX.128.66.0F.WIG 74 /r` | `VPCMPEQB k1 {k2}, xmm2, xmm3 /m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compare packed bytes in xmm3/m128 and xmm2 for equality and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |
| `EVEX.256.66.0F.WIG 74 /r` | `VPCMPEQB k1 {k2}, ymm2, ymm3 /m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compare packed bytes in ymm3/m256 and ymm2 for equality and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |
| `EVEX.512.66.0F.WIG 74 /r` | `VPCMPEQB k1 {k2}, zmm2, zmm3 /m512` | AVX512BW OR AVX10.1                | Compare packed bytes in zmm3/m512 and zmm2 for equality and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |

The entry title names the instruction ("Compare Packed Data for Equal", reordered here to follow the
letters), and the `V` in front stands for its VEX prefix: "If the VEX prefix is present all the
operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `B` comes from the entry's Description: "The (V)PCMPEQB instruction compares
the corresponding bytes in the destination and source operands".

For `vpcmpeqb xmm1, xmm2, xmm3`, byte 0 on the right, in hex:

```
xmm2    aa  99  88  77  66  55  44  33  22  00  10  05  ff  7f  01  80
xmm3    aa  90  88  70  60  55  40  33  23  00  11  05  00  7f  80  01
      ----------------------------------------------------------------
xmm1    ff  00  ff  00  00  ff  00  ff  00  ff  00  ff  00  ff  00  00
```

Each equal pair gives a byte of all ones and each unequal pair a byte of zeros, a mask that
[`vpmovmskb`](vpmovmskb.md) or [`vpblendvb`](vpblendvb.md) can read.

## Related

- [`pcmpeqb`](pcmpeqb.md) -- the legacy form.
- [`vpcmpeqw`](vpcmpeqw.md), [`vpcmpeqd`](vpcmpeqd.md), [`vpcmpeqq`](vpcmpeqq.md) -- compare wider
  elements.
- [`vpcmpgtb`](vpcmpgtb.md) -- compares signed bytes for greater than.
