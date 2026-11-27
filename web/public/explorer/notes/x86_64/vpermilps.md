# `vpermilps` -- **V**EX-Encoded **Perm**ute **I**n-**L**ane of Quadruples of **P**acked **S**ingle Precision Floating-Point Values

[VPERMILPS -- Permute In-Lane of Quadruples of Single Precision Floating-Point
Values](sdm/vpermilps.md)

## Opcodes

| Opcode                         | Instruction                                       | CPUID                             | Description                                                                                                                                |
| ------------------------------ | ------------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F38.W0 0C /r`     | `VPERMILPS xmm1, xmm2, xmm3/m128`                 | AVX                               | Permute single precision floating-point values in xmm2 using controls from xmm3/m128 and store result in xmm1.                             |
| `VEX.128.66.0F3A.W0 04 /r ib`  | `VPERMILPS xmm1, xmm2/m128, imm8`                 | AVX                               | Permute single precision floating-point values in xmm2/m128 using controls from imm8 and store result in xmm1.                             |
| `VEX.256.66.0F38.W0 0C /r`     | `VPERMILPS ymm1, ymm2, ymm3/m256`                 | AVX                               | Permute single precision floating-point values in ymm2 using controls from ymm3/m256 and store result in ymm1.                             |
| `VEX.256.66.0F3A.W0 04 /r ib`  | `VPERMILPS ymm1, ymm2/m256, imm8`                 | AVX                               | Permute single precision floating-point values in ymm2/m256 using controls from imm8 and store result in ymm1.                             |
| `EVEX.128.66.0F38.W0 0C /r`    | `VPERMILPS xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Permute single-precision floating-point values xmm2 using control from xmm3/m128/m32bcst and store the result in xmm1 using writemask k1.  |
| `EVEX.256.66.0F38.W0 0C /r`    | `VPERMILPS ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Permute single-precision floating-point values ymm2 using control from ymm3/m256/m32bcst and store the result in ymm1 using writemask k1.  |
| `EVEX.512.66.0F38.W0 0C /r`    | `VPERMILPS zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Permute single-precision floating-point values zmm2 using control from zmm3/m512/m32bcst and store the result in zmm1 using writemask k1.  |
| `EVEX.128.66.0F3A.W0 04 /r ib` | `VPERMILPS xmm1 {k1}{z}, xmm2/m128/m32bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Permute single-precision floating-point values xmm2/m128/m32bcst using controls from imm8 and store the result in xmm1 using writemask k1. |
| `EVEX.256.66.0F3A.W0 04 /r ib` | `VPERMILPS ymm1 {k1}{z}, ymm2/m256/m32bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Permute single-precision floating-point values ymm2/m256/m32bcst using controls from imm8 and store the result in ymm1 using writemask k1. |
| `EVEX.512.66.0F3A.W0 04 /r ib` | `VPERMILPS zmm1 {k1}{z}, zmm2/m512/m32bcst, imm8` | AVX512F OR AVX10.1                | Permute single-precision floating-point values zmm2/m512/m32bcst using controls from imm8 and store the result in zmm1 using writemask k1. |

The SDM prints the last row's `ib` at the start of its instruction cell (`ibVPERMILPS`); it is
moved to the opcode here, where the other immediate rows carry it.

The `V` stands for the VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title names the rest, and the `PS` is the operand type code "ps
128-bit or 256-bit packed single precision floating-point data." (Volume 2D, section A.2.2, page
A-3).

The lane is the 128-bit region: "Each quadruple of source elements must lie in the same 128-bit
region as the destination."

For `vpermilps ymm1, ymm2, 0x1b`, dword 0 on the right, each two-bit field of imm8 (binary
00 01 10 11) picks a dword from the same 128-bit half of `ymm2`, and both halves use the same
fields:

```
dword            7     6     5     4     3     2     1     0
ymm2            a7    a6    a5    a4    a3    a2    a1    a0
imm8            00    01    10    11    00    01    10    11
            ------------------------------------------------
ymm1            a4    a5    a6    a7    a0    a1    a2    a3
```

In the register form, each dword of the control operand gives its own index in bits 1:0. For
`vpermilps xmm1, xmm2, xmm3`, with the control dwords in decimal:

```
dword            3     2     1     0
xmm2            a3    a2    a1    a0
xmm3             1     6     0     3
            ------------------------
xmm1            a1    a2    a0    a3
```

The control 6 is binary 110, so its bits 1:0 pick a2.

## Related

- [`vpermilpd`](vpermilpd.md) -- permutes double precision values.
- [`vpermps`](vpermps.md) -- the AVX2 permute across the whole register.
- [`vshufps`](vshufps.md) -- shuffles single precision values from two sources.
- [`vperm2f128`](vperm2f128.md) -- permutes whole 128-bit fields.
