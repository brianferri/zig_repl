# `vpmaxsd` -- **V**EX-Encoded **P**acked **Max**imum of **S**igned **D**word Integers

[PMAXSB/PMAXSW/PMAXSD/PMAXSQ -- Maximum of Packed Signed Integers](sdm/pmaxsb.md)

## Opcodes

| Opcode                      | Instruction                                     | CPUID                             | Description                                                                                                                    |
| --------------------------- | ----------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F38.WIG 3D /r` | `VPMAXSD xmm1, xmm2, xmm3/m128`                 | AVX                               | Compare packed signed dword integers in xmm2 and xmm3/m128 and store packed maximum values in xmm1.                            |
| `VEX.256.66.0F38.WIG 3D /r` | `VPMAXSD ymm1, ymm2, ymm3/m256`                 | AVX2                              | Compare packed signed dword integers in ymm2 and ymm3/m256 and store packed maximum values in ymm1.                            |
| `EVEX.128.66.0F38.W0 3D /r` | `VPMAXSD xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Compare packed signed dword integers in xmm2 and xmm3/m128/m32bcst and store packed maximum values in xmm1 using writemask k1. |
| `EVEX.256.66.0F38.W0 3D /r` | `VPMAXSD ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Compare packed signed dword integers in ymm2 and ymm3/m256/m32bcst and store packed maximum values in ymm1 using writemask k1. |
| `EVEX.512.66.0F38.W0 3D /r` | `VPMAXSD zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Compare packed signed dword integers in zmm2 and zmm3/m512/m32bcst and store packed maximum values in zmm1 using writemask k1. |

The entry title names the instruction ("Maximum of Packed Signed Integers", reordered here to follow
the letters), and the `V` in front stands for its VEX prefix: "If the VEX prefix is present all the
operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `D` comes from the rows' description: "Compare packed signed dword
integers".

For the AVX2 form `vpmaxsd ymm1, ymm2, ymm3`, doubleword 0 on the right, values read as signed:

```
ymm2         3     -10      10       0  100000 -100000       5      -1
ymm3         3     -20      20       0 -100000  100000      -5       1
      ----------------------------------------------------------------
ymm1         3     -10      20       0  100000  100000       5       1
```

Doubleword 0 picks 1 over -1; [`vpmaxud`](vpmaxud.md) would read -1 as 4294967295 and pick it.

## Related

- [`pmaxsd`](pmaxsd.md) -- the legacy SSE4.1 form.
- [`vpmaxsb`](vpmaxsb.md), [`vpmaxsw`](vpmaxsw.md) -- the maximum of narrower signed elements.
- [`vpmaxud`](vpmaxud.md) -- the unsigned counterpart.
- [`vpminsd`](vpminsd.md) -- the minimum.
