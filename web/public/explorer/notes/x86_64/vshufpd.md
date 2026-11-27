# `vshufpd` -- **V**EX-Encoded Interleave **Shuf**fle, **P**acked Pairs of **D**ouble Precision Floating-Point Values

[SHUFPD -- Packed Interleave Shuffle of Pairs of Double Precision Floating-Point
Values](sdm/shufpd.md)

## Opcodes

| Opcode                       | Instruction                                          | CPUID                             | Description                                                                                                                                                                                   |
| ---------------------------- | ---------------------------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG C6 /r ib` | `VSHUFPD xmm1, xmm2, xmm3/m128, imm8`                | AVX                               | Shuffle two pairs of double precision floating-point values from xmm2 and xmm3/m128 using imm8 to select from each pair, interleaved result is stored in xmm1.                                |
| `VEX.256.66.0F.WIG C6 /r ib` | `VSHUFPD ymm1, ymm2, ymm3/m256, imm8`                | AVX                               | Shuffle four pairs of double precision floating-point values from ymm2 and ymm3/m256 using imm8 to select from each pair, interleaved result is stored in xmm1.                               |
| `EVEX.128.66.0F.W1 C6 /r ib` | `VSHUFPD xmm1{k1}{z}, xmm2, xmm3/m128/m64bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Shuffle two pairs of double precision floating-point values from xmm2 and xmm3/m128/m64bcst using imm8 to select from each pair. store interleaved results in xmm1 subject to writemask k1.   |
| `EVEX.256.66.0F.W1 C6 /r ib` | `VSHUFPD ymm1{k1}{z}, ymm2, ymm3/m256/m64bcst, imm8` | (AVX512VL AND AVX512F) OR AVX10.1 | Shuffle four pairs of double precision floating-point values from ymm2 and ymm3/m256/m64bcst using imm8 to select from each pair. store interleaved results in ymm1 subject to writemask k1.  |
| `EVEX.512.66.0F.W1 C6 /r ib` | `VSHUFPD zmm1{k1}{z}, zmm2, zmm3/m512/m64bcst, imm8` | AVX512F OR AVX10.1                | Shuffle eight pairs of double precision floating-point values from zmm2 and zmm3/m512/m64bcst using imm8 to select from each pair. store interleaved results in zmm1 subject to writemask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title gives the rest.

For `vshufpd ymm1, ymm2, ymm3, 0x06`, quadword 0 on the right, bit `k` of imm8 picks the element
of result quadword `k` from its pair: from `ymm2` for even `k`, from `ymm3` for odd `k`, within
the same 128-bit half:

```
qword            3     2     1     0
ymm2            a3    a2    a1    a0
ymm3            b3    b2    b1    b0
imm8 bit         0     1     1     0
            ------------------------
ymm1            b2    a3    b1    a0
```

The 256-bit form reads bits 0 to 3 of imm8, one per result quadword.

## Related

- [`shufpd`](shufpd.md) -- the legacy SSE2 form.
- [`vshufps`](vshufps.md) -- shuffles single precision values.
- [`vunpckhpd`](vunpckhpd.md), [`vunpcklpd`](vunpcklpd.md) -- interleave the high or low
  double precision values.
