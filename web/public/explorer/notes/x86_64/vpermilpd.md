# `vpermilpd` -- **V**EX-Encoded **Perm**ute **I**n-**L**ane of Pairs of **P**acked **D**ouble Precision Floating-Point Values

[VPERMILPD -- Permute In-Lane of Pairs of Double Precision Floating-Point Values](sdm/vpermilpd.md)

## Opcodes

| Opcode                         | Instruction                                       | CPUID                             | Description                                                                                                                                   |
| ------------------------------ | ------------------------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.W0 0D /r`     | `VPERMILPD xmm1, xmm2, xmm3/m128`                 | AVX                               | Permute double precision floating-point values in xmm2 using controls from xmm3/m128 and store result in xmm1.                                |
| `VEX.256.66.0F38.W0 0D /r`     | `VPERMILPD ymm1, ymm2, ymm3/m256`                 | AVX                               | Permute double precision floating-point values in ymm2 using controls from ymm3/m256 and store result in ymm1.                                |
| `EVEX.128.66.0F38.W1 0D /r`    | `VPERMILPD xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Permute double precision floating-point values in xmm2 using control from xmm3/m128/m64bcst and store the result in xmm1 using writemask k1.  |
| `EVEX.256.66.0F38.W1 0D /r`    | `VPERMILPD ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Permute double precision floating-point values in ymm2 using control from ymm3/m256/m64bcst and store the result in ymm1 using writemask k1.  |
| `EVEX.512.66.0F38.W1 0D /r`    | `VPERMILPD zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst` | AVX512F OR AVX10.1                | Permute double precision floating-point values in zmm2 using control from zmm3/m512/m64bcst and store the result in zmm1 using writemask k1.  |
| `VEX.128.66.0F3A.W0 05 /r ib`  | `VPERMILPD xmm1, xmm2/m128, imm8`                 | AVX                               | Permute double precision floating-point values in xmm2/m128 using controls from imm8.                                                         |
| `VEX.256.66.0F3A.W0 05 /r ib`  | `VPERMILPD ymm1, ymm2/m256, imm8`                 | AVX                               | Permute double precision floating-point values in ymm2/m256 using controls from imm8.                                                         |
| `EVEX.128.66.0F3A.W1 05 /r ib` | `VPERMILPD xmm1 {k1}{z}, xmm2/m128/m64bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Permute double precision floating-point values in xmm2/m128/m64bcst using controls from imm8 and store the result in xmm1 using writemask k1. |
| `EVEX.256.66.0F3A.W1 05 /r ib` | `VPERMILPD ymm1 {k1}{z}, ymm2/m256/m64bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Permute double precision floating-point values in ymm2/m256/m64bcst using controls from imm8 and store the result in ymm1 using writemask k1. |
| `EVEX.512.66.0F3A.W1 05 /r ib` | `VPERMILPD zmm1 {k1}{z}, zmm2/m512/m64bcst, imm8` | AVX512F OR AVX10.1                | Permute double precision floating-point values in zmm2/m512/m64bcst using controls from imm8 and store the result in zmm1 using writemask k1. |

The `V` stands for the VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title names the rest, and the `PD` is the operand type code "pd
128-bit or 256-bit packed double precision floating-point data." (Volume 2D, section A.2.2, page
A-3).

The lane is the 128-bit region: "Each pair of source elements must lie in the same 128-bit region
as the destination."

For `vpermilpd ymm1, ymm2, 0x05`, quadword 0 on the right, bit `k` of imm8 picks which value of
its own pair result quadword `k` takes:

```
qword            3     2     1     0
ymm2            a3    a2    a1    a0
imm8 bit         0     1     0     1
            ------------------------
ymm1            a2    a3    a0    a1
```

In the register form, each quadword of the control operand gives the index in its bit 1. For
`vpermilpd xmm1, xmm2, xmm3`, with the control quadwords in decimal:

```
qword            1     0
xmm2            a1    a0
xmm3             1     2
            ------------
xmm1            a0    a1
```

The control 2 has bit 1 set and picks a1; the control 1 has bit 1 clear and picks a0.

## Related

- [`vpermilps`](vpermilps.md) -- permutes single precision values.
- [`vpermpd`](vpermpd.md) -- the AVX2 permute across the whole register.
- [`vshufpd`](vshufpd.md) -- shuffles double precision values from two sources.
- [`vperm2f128`](vperm2f128.md) -- permutes whole 128-bit fields.
