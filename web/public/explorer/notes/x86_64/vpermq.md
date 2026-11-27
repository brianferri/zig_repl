# `vpermq` -- **V**EX **Perm**ute **Q**words

[VPERMQ -- Qwords Element Permutation](sdm/vpermq.md)

## Opcodes

| Opcode                         | Instruction                                    | CPUID                             | Description                                                                             |
| ------------------------------ | ---------------------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------- |
| `VEX.256.66.0F3A.W1 00 /r ib`  | `VPERMQ ymm1, ymm2/m256, imm8`                 | AVX2                              | Permute qwords in ymm2/m256 using indices in imm8 and store the result in ymm1.         |
| `EVEX.256.66.0F3A.W1 00 /r ib` | `VPERMQ ymm1 {k1}{z}, ymm2/m256/m64bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Permute qwords in ymm2/m256/m64bcst using indexes in imm8 and store the result in ymm1. |
| `EVEX.512.66.0F3A.W1 00 /r ib` | `VPERMQ zmm1 {k1}{z}, zmm2/m512/m64bcst, imm8` | AVX512F OR AVX10.1                | Permute qwords in zmm2/m512/m64bcst using indices in imm8 and store the result in zmm1. |
| `EVEX.256.66.0F38.W1 36 /r`    | `VPERMQ ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Permute qwords in ymm3/m256/m64bcst using indexes in ymm2 and store the result in ymm1. |
| `EVEX.512.66.0F38.W1 36 /r`    | `VPERMQ zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst` | AVX512F OR AVX10.1                | Permute qwords in zmm3/m512/m64bcst using indices in zmm2 and store the result in zmm1. |

The opcode-table descriptions name it Permute qwords. The `V` stands for the VEX prefix: "If the VEX
prefix is present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the
[Intel SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

In the immediate form, each two-bit field of the immediate selects one of the four quadwords of
the source for the matching quadword of the result, across both 128-bit halves.

For `vpermq ymm1, ymm2, 0xd8`, quadword 0 on the right, with imm8 in binary 11 01 10 00:

```
qword            3     2     1     0
ymm2            a3    a2    a1    a0
imm8            11    01    10    00
            ------------------------
ymm1            a3    a1    a2    a0
```

Quadwords 1 and 2 trade places, so a2 moves from the high half to the low half and a1 the other
way.

## Related

- [`vpermpd`](vpermpd.md) -- the same permutation of double precision elements.
- [`vpermd`](vpermd.md) -- permutes doublewords by a register of indices.
- [`vperm2i128`](vperm2i128.md) -- permutes 128-bit halves.
