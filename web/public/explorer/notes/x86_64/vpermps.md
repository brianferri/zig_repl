# `vpermps` -- **V**EX **Perm**ute **P**acked **S**ingle Precision Floating-Point Elements

[VPERMPS -- Permute Single Precision Floating-Point Elements](sdm/vpermps.md)

## Opcodes

| Opcode                      | Instruction                                     | CPUID                             | Description                                                                                                                                        |
| --------------------------- | ----------------------------------------------- | --------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.256.66.0F38.W0 16 /r`  | `VPERMPS ymm1, ymm2, ymm3/m256`                 | AVX2                              | Permute single precision floating-point elements in ymm3/m256 using indices in ymm2 and store the result in ymm1.                                  |
| `EVEX.256.66.0F38.W0 16 /r` | `VPERMPS ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Permute single-precision floating-point elements in ymm3/m256/m32bcst using indexes in ymm2 and store the result in ymm1 subject to write mask k1. |
| `EVEX.512.66.0F38.W0 16 /r` | `VPERMPS zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Permute single-precision floating-point values in zmm3/m512/m32bcst using indices in zmm2 and store the result in zmm1 subject to write mask k1.   |

The entry title doesn't spell out the P; it is the Packed of the SDM's other PS titles (ADDPS -- Add
Packed Single Precision Floating-Point Values). The `V` stands for the VEX prefix: "If the VEX
prefix is present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the
[Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Each index selects from all eight elements of the source, across both 128-bit halves.

For `vpermps ymm1, ymm2, ymm3`, dword 0 on the right, the indices in `ymm2` (in decimal) pick
elements of `ymm3`:

```
dword            7     6     5     4     3     2     1     0
ymm2             1     0     3     2     5     4     7     6
ymm3            b7    b6    b5    b4    b3    b2    b1    b0
            ------------------------------------------------
ymm1            b1    b0    b3    b2    b5    b4    b7    b6
```

These indices swap the two 128-bit halves and, within each, the adjacent pairs.

## Related

- [`vpermd`](vpermd.md) -- the same permutation of doubleword integers.
- [`vpermpd`](vpermpd.md) -- permutes double precision elements by an immediate.
- [`vpermilps`](vpermilps.md) -- permutes within each 128-bit lane.
