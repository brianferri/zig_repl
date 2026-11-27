# `vpcmpgtb` -- **V**EX-Encoded **P**acked **C**o**mp**are for **G**reater **T**han of Signed **B**yte Integers

[PCMPGTB/PCMPGTW/PCMPGTD -- Compare Packed Signed Integers for Greater Than](sdm/pcmpgtb.md)

## Opcodes

| Opcode                     | Instruction                         | CPUID                              | Description                                                                                                                                                                           |
| -------------------------- | ----------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 64 /r`  | `VPCMPGTB xmm1, xmm2, xmm3/m128`    | AVX                                | Compare packed signed byte integers in xmm2 and xmm3/m128 for greater than.                                                                                                           |
| `VEX.256.66.0F.WIG 64 /r`  | `VPCMPGTB ymm1, ymm2, ymm3/m256`    | AVX2                               | Compare packed signed byte integers in ymm2 and ymm3/m256 for greater than.                                                                                                           |
| `EVEX.128.66.0F.WIG 64 /r` | `VPCMPGTB k1 {k2}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compare packed signed byte integers in xmm2 and xmm3/m128 for greater than, and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |
| `EVEX.256.66.0F.WIG 64 /r` | `VPCMPGTB k1 {k2}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compare packed signed byte integers in ymm2 and ymm3/m256 for greater than, and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |
| `EVEX.512.66.0F.WIG 64 /r` | `VPCMPGTB k1 {k2}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Compare packed signed byte integers in zmm2 and zmm3/m512 for greater than, and set vector mask k1 to reflect the zero/nonzero status of each element of the result, under writemask. |

The entry title names the instruction ("Compare Packed Signed Integers for Greater Than", reordered
here to follow the letters), and the `V` in front stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `B` comes from the rows' description: "Compare packed signed byte integers".

For `vpcmpgtb xmm1, xmm2, xmm3`, byte 0 on the right, in hex, the same bytes as the
[`vpcmpeqb`](vpcmpeqb.md) figure; a result byte is all ones where the byte of `xmm2` is greater:

```
xmm2    aa  99  88  77  66  55  44  33  22  00  10  05  ff  7f  01  80
xmm3    aa  90  88  70  60  55  40  33  23  00  11  05  00  7f  80  01
      ----------------------------------------------------------------
xmm1    00  ff  00  ff  ff  00  ff  00  00  00  00  00  00  00  ff  00
```

The bytes are signed, so 80 is -128 and ff is -1: byte 0 (80 > 01) and byte 3 (ff > 00) are
false, and byte 1 (01 > 80) is true. Byte 14 compares 99 (-103) with 90 (-112) and is true.

## Related

- [`pcmpgtb`](pcmpgtb.md) -- the legacy form.
- [`vpcmpgtw`](vpcmpgtw.md), [`vpcmpgtd`](vpcmpgtd.md), [`vpcmpgtq`](vpcmpgtq.md) -- compare wider
  elements.
- [`vpcmpeqb`](vpcmpeqb.md) -- compares bytes for equality.
