# `vpmaxsw` -- **V**EX-Encoded **P**acked **Max**imum of **S**igned **W**ord Integers

[PMAXSB/PMAXSW/PMAXSD/PMAXSQ -- Maximum of Packed Signed Integers](sdm/pmaxsb.md)

## Opcodes

| Opcode                     | Instruction                            | CPUID                              | Description                                                                                                           |
| -------------------------- | -------------------------------------- | ---------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG EE /r`  | `VPMAXSW xmm1, xmm2, xmm3/m128`        | AVX                                | Compare packed signed word integers in xmm3/m128 and xmm2 and store packed maximum values in xmm1.                    |
| `VEX.256.66.0F.WIG EE /r`  | `VPMAXSW ymm1, ymm2, ymm3/m256`        | AVX2                               | Compare packed signed word integers in ymm3/m256 and ymm2 and store packed maximum values in ymm1.                    |
| `EVEX.128.66.0F.WIG EE /r` | `VPMAXSW xmm1{k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compare packed signed word integers in xmm2 and xmm3/m128 and store packed maximum values in xmm1 under writemask k1. |
| `EVEX.256.66.0F.WIG EE /r` | `VPMAXSW ymm1{k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compare packed signed word integers in ymm2 and ymm3/m256 and store packed maximum values in ymm1 under writemask k1. |
| `EVEX.512.66.0F.WIG EE /r` | `VPMAXSW zmm1{k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Compare packed signed word integers in zmm2 and zmm3/m512 and store packed maximum values in zmm1 under writemask k1. |

The entry title names the instruction ("Maximum of Packed Signed Integers", reordered here to follow
the letters), and the `V` in front stands for its VEX prefix: "If the VEX prefix is present all the
operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `W` comes from the rows' description: "Compare packed signed word integers".

For `vpmaxsw xmm1, xmm2, xmm3`, word 0 on the right, values read as signed:

```
xmm2        3  -1000   1000      0  32767 -32768      5     -1
xmm3        3  -2000   2000      0 -32768  32767     -5      1
      --------------------------------------------------------
xmm1        3  -1000   2000      0  32767  32767      5      1
```

Word 0 picks 1 over -1. [`vpmaxuw`](vpmaxuw.md) reads the same words as 65535 and 1 and picks
65535.

## Related

- [`pmaxsw`](pmaxsw.md) -- the legacy form.
- [`vpmaxsb`](vpmaxsb.md), [`vpmaxsd`](vpmaxsd.md) -- the maximum of other signed element sizes.
- [`vpmaxuw`](vpmaxuw.md) -- the unsigned counterpart.
- [`vpminsw`](vpminsw.md) -- the minimum.
