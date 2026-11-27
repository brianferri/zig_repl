# `vpcmpgtw` -- **V**EX-Encoded **P**acked **C**o**mp**are for **G**reater **T**han of Signed **W**ord Integers

[PCMPGTB/PCMPGTW/PCMPGTD -- Compare Packed Signed Integers for Greater Than](sdm/pcmpgtb.md)

## Opcodes

| Opcode                     | Instruction                         | CPUID                              | Description                                                                                                                                                                           |
| -------------------------- | ----------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 65 /r`  | `VPCMPGTW xmm1, xmm2, xmm3/m128`    | AVX                                | Compare packed signed word integers in xmm2 and xmm3/m128 for greater than.                                                                                                           |
| `VEX.256.66.0F.WIG 65 /r`  | `VPCMPGTW ymm1, ymm2, ymm3/m256`    | AVX2                               | Compare packed signed word integers in ymm2 and ymm3/m256 for greater than.                                                                                                           |
| `EVEX.128.66.0F.WIG 65 /r` | `VPCMPGTW k1 {k2}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compare packed signed word integers in xmm2 and xmm3/m128 for greater than, and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |
| `EVEX.256.66.0F.WIG 65 /r` | `VPCMPGTW k1 {k2}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compare packed signed word integers in ymm2 and ymm3/m256 for greater than, and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |
| `EVEX.512.66.0F.WIG 65 /r` | `VPCMPGTW k1 {k2}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Compare packed signed word integers in zmm2 and zmm3/m512 for greater than, and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |

The entry title names the instruction ("Compare Packed Signed Integers for Greater Than", reordered
here to follow the letters), and the `V` in front stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `W` comes from the rows' description: "Compare packed signed word integers".

For `vpcmpgtw xmm1, xmm2, xmm3`, word 0 on the right, in hex; a result word is all ones where the
word of `xmm2` is greater:

```
xmm2   abcd 00ff 0000 1234 ffff 7fff 0001 8000
xmm3   abcd 00ff 0001 1234 0000 7fff 8000 0001
      ----------------------------------------
xmm1   0000 0000 0000 0000 0000 0000 ffff 0000
```

The words are signed: 8000 is -32768 and ffff is -1, so only word 1 (0001 > 8000) is true.

## Related

- [`pcmpgtw`](pcmpgtw.md) -- the legacy form.
- [`vpcmpgtb`](vpcmpgtb.md), [`vpcmpgtd`](vpcmpgtd.md), [`vpcmpgtq`](vpcmpgtq.md) -- compare other
  element sizes.
- [`vpcmpeqw`](vpcmpeqw.md) -- compares words for equality.
