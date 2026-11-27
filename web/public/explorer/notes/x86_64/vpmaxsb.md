# `vpmaxsb` -- **V**EX-Encoded **P**acked **Max**imum of **S**igned **B**yte Integers

[PMAXSB/PMAXSW/PMAXSD/PMAXSQ -- Maximum of Packed Signed Integers](sdm/pmaxsb.md)

## Opcodes

| Opcode                       | Instruction                            | CPUID                              | Description                                                                                                           |
| ---------------------------- | -------------------------------------- | ---------------------------------- | --------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 3C /r`  | `VPMAXSB xmm1, xmm2, xmm3/m128`        | AVX                                | Compare packed signed byte integers in xmm2 and xmm3/m128 and store packed maximum values in xmm1.                    |
| `VEX.256.66.0F38.WIG 3C /r`  | `VPMAXSB ymm1, ymm2, ymm3/m256`        | AVX2                               | Compare packed signed byte integers in ymm2 and ymm3/m256 and store packed maximum values in ymm1.                    |
| `EVEX.128.66.0F38.WIG 3C /r` | `VPMAXSB xmm1{k1}{z}, xmm2, xmm3/m128` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compare packed signed byte integers in xmm2 and xmm3/m128 and store packed maximum values in xmm1 under writemask k1. |
| `EVEX.256.66.0F38.WIG 3C /r` | `VPMAXSB ymm1{k1}{z}, ymm2, ymm3/m256` | (AVX512VL AND AVX512BW) OR AVX10.1 | Compare packed signed byte integers in ymm2 and ymm3/m256 and store packed maximum values in ymm1 under writemask k1. |
| `EVEX.512.66.0F38.WIG 3C /r` | `VPMAXSB zmm1{k1}{z}, zmm2, zmm3/m512` | AVX512BW OR AVX10.1                | Compare packed signed byte integers in zmm2 and zmm3/m512 and store packed maximum values in zmm1 under writemask k1. |

The entry title names the instruction ("Maximum of Packed Signed Integers", reordered here to follow
the letters), and the `V` in front stands for its VEX prefix: "If the VEX prefix is present all the
operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `B` comes from the rows' description: "Compare packed signed byte integers".

For `vpmaxsb xmm1, xmm2, xmm3`, byte 0 on the right, values read as signed:

```
xmm2      8    7    6    5    4    3    2    1    3  -10   10    0  127 -128    5   -1
xmm3      1    2    3    4    5    6    7    8    3  -20   20    0 -128  127   -5    1
      --------------------------------------------------------------------------------
xmm1      8    7    6    5    5    6    7    8    3  -10   20    0  127  127    5    1
```

Byte 0 picks 1 over -1. [`vpmaxub`](vpmaxub.md) reads the same bytes as 255 and 1 and picks 255.

## Related

- [`pmaxsb`](pmaxsb.md) -- the legacy SSE4.1 form.
- [`vpmaxsw`](vpmaxsw.md), [`vpmaxsd`](vpmaxsd.md) -- the maximum of wider signed elements.
- [`vpmaxub`](vpmaxub.md) -- the unsigned counterpart.
- [`vpminsb`](vpminsb.md) -- the minimum.
