# `vpermpd` -- **V**EX **Perm**ute **P**acked **D**ouble Precision Floating-Point Elements

[VPERMPD -- Permute Double Precision Floating-Point Elements](sdm/vpermpd.md)

## Opcodes

| Opcode                         | Instruction                                     | CPUID                             | Description                                                                                                                                       |
| ------------------------------ | ----------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.256.66.0F3A.W1 01 /r ib`  | `VPERMPD ymm1, ymm2/m256, imm8`                 | AVX2                              | Permute double precision floating-point elements in ymm2/m256 using indices in imm8 and store the result in ymm1.                                 |
| `EVEX.256.66.0F3A.W1 01 /r ib` | `VPERMPD ymm1 {k1}{z}, ymm2/m256/m64bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Permute double precision floating-point elements in ymm2/m256/m64bcst using indexes in imm8 and store the result in ymm1 subject to writemask k1. |
| `EVEX.512.66.0F3A.W1 01 /r ib` | `VPERMPD zmm1 {k1}{z}, zmm2/m512/m64bcst, imm8` | AVX512F OR AVX10.1                | Permute double precision floating-point elements in zmm2/m512/m64bcst using indices in imm8 and store the result in zmm1 subject to writemask k1. |
| `EVEX.256.66.0F38.W1 16 /r`    | `VPERMPD ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Permute double precision floating-point elements in ymm3/m256/m64bcst using indexes in ymm2 and store the result in ymm1 subject to writemask k1. |
| `EVEX.512.66.0F38.W1 16 /r`    | `VPERMPD zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst` | AVX512F OR AVX10.1                | Permute double precision floating-point elements in zmm3/m512/m64bcst using indices in zmm2 and store the result in zmm1 subject to writemask k1. |

The entry title doesn't spell out the P; it is the Packed of the SDM's other PD titles (ADDPD -- Add
Packed Double Precision Floating-Point Values). The `V` stands for the VEX prefix: "If the VEX
prefix is present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the
[Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

In the immediate form, each two-bit field of the immediate selects one of the four elements of the
source for the matching element of the result, across both 128-bit halves.

For `vpermpd ymm1, ymm2, 0x1b`, quadword 0 on the right, with imm8 in binary 00 01 10 11:

```
qword            3     2     1     0
ymm2            a3    a2    a1    a0
imm8            00    01    10    11
            ------------------------
ymm1            a0    a1    a2    a3
```

This immediate reverses all four elements, which takes each one into the other 128-bit half.

## Related

- [`vpermq`](vpermq.md) -- the same permutation of quadword integers.
- [`vpermps`](vpermps.md) -- permutes single precision elements by a register of indices.
- [`vpermilpd`](vpermilpd.md) -- permutes within each 128-bit lane.
