# `vpminud` -- **V**EX-Encoded **P**acked **Min**imum of **U**nsigned **D**word Integers

[PMINUD/PMINUQ -- Minimum of Packed Unsigned Integers](sdm/pminud.md)

## Opcodes

| Opcode                      | Instruction                                     | CPUID                             | Description                                                                                                                      |
| --------------------------- | ----------------------------------------------- | --------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.WIG 3B /r` | `VPMINUD xmm1, xmm2, xmm3/m128`                 | AVX                               | Compare packed unsigned dword integers in xmm2 and xmm3/m128 and store packed minimum values in xmm1.                            |
| `VEX.256.66.0F38.WIG 3B /r` | `VPMINUD ymm1, ymm2, ymm3/m256`                 | AVX2                              | Compare packed unsigned dword integers in ymm2 and ymm3/m256 and store packed minimum values in ymm1.                            |
| `EVEX.128.66.0F38.W0 3B /r` | `VPMINUD xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Compare packed unsigned dword integers in xmm2 and xmm3/m128/m32bcst and store packed minimum values in xmm1 under writemask k1. |
| `EVEX.256.66.0F38.W0 3B /r` | `VPMINUD ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Compare packed unsigned dword integers in ymm2 and ymm3/m256/m32bcst and store packed minimum values in ymm1 under writemask k1. |
| `EVEX.512.66.0F38.W0 3B /r` | `VPMINUD zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Compare packed unsigned dword integers in zmm2 and zmm3/m512/m32bcst and store packed minimum values in zmm1 under writemask k1. |

The entry title names the instruction ("Minimum of Packed Unsigned Integers", reordered here to
follow the letters), and the `V` in front stands for its VEX prefix: "If the VEX prefix is present
all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The `D` comes from the rows' description: "Compare packed unsigned dword
integers".

For the AVX2 form `vpminud ymm1, ymm2, ymm3`, doubleword 0 on the right, in hex:

```
ymm2   00000003 fffffff6 0000000a 00000000 7fffffff 80000000 00000005 ffffffff
ymm3   00000003 ffffffec 00000014 00000000 80000000 7fffffff fffffffb 00000001
      ------------------------------------------------------------------------
ymm1   00000003 ffffffec 0000000a 00000000 7fffffff 7fffffff 00000005 00000001
```

Read unsigned, 7fffffff is below 80000000 and 1 is below ffffffff, so doubleword 0 picks 1 and
doublewords 2 and 3 pick 7fffffff. [`vpminsd`](vpminsd.md) picks the other way on each of them.

## Related

- [`pminud`](pminud.md) -- the legacy SSE4.1 form.
- [`vpminub`](vpminub.md), [`vpminuw`](vpminuw.md) -- the minimum of narrower unsigned elements.
- [`vpminsd`](vpminsd.md) -- the signed counterpart.
- [`vpmaxud`](vpmaxud.md) -- the maximum.
