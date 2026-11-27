# `vpermd` -- **V**EX **Perm**ute Packed **D**oubleword Elements

[VPERMD/VPERMW -- Permute Packed Doubleword/Word Elements](sdm/vpermd.md)

## Opcodes

| Opcode                      | Instruction                                    | CPUID                             | Description                                                                                                     |
| --------------------------- | ---------------------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| `VEX.256.66.0F38.W0 36 /r`  | `VPERMD ymm1, ymm2, ymm3/m256`                 | AVX2                              | Permute doublewords in ymm3/m256 using indices in ymm2 and store the result in ymm1.                            |
| `EVEX.256.66.0F38.W0 36 /r` | `VPERMD ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Permute doublewords in ymm3/m256/m32bcst using indexes in ymm2 and store the result in ymm1 using writemask k1. |
| `EVEX.512.66.0F38.W0 36 /r` | `VPERMD zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Permute doublewords in zmm3/m512/m32bcst using indices in zmm2 and store the result in zmm1 using writemask k1. |

The `V` stands for the VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Each index selects from all eight doublewords of the source, across both 128-bit halves.

For `vpermd ymm1, ymm2, ymm3`, dword 0 on the right, the indices in `ymm2` (in decimal) pick
dwords of `ymm3`:

```
dword            7     6     5     4     3     2     1     0
ymm2             0     1     2     3     4     5     6     9
ymm3            b7    b6    b5    b4    b3    b2    b1    b0
            ------------------------------------------------
ymm1            b0    b1    b2    b3    b4    b5    b6    b1
```

Index 0 brings b0 from the low half into dword 7. Each index reads only bits 2:0, so 9 (binary
1001) picks b1.

## Related

- [`vpermps`](vpermps.md) -- the same permutation of single precision elements.
- [`vpermq`](vpermq.md) -- permutes quadwords by an immediate.
- [`pshufd`](pshufd.md) -- shuffles doublewords by an immediate.
