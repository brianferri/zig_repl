# `vpsrlvd` -- **V**EX **P**acked **S**hift **R**ight **L**ogical, **V**ariable, **D**oublewords

[VPSRLVW/VPSRLVD/VPSRLVQ -- Variable Bit Shift Right Logical](sdm/vpsrlvw.md)

## Opcodes

| Opcode                      | Instruction                                     | CPUID                             | Description                                                                                                                                    |
| --------------------------- | ----------------------------------------------- | --------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.W0 45 /r`  | `VPSRLVD xmm1, xmm2, xmm3/m128`                 | AVX2                              | Shift doublewords in xmm2 right by amount specified in the corresponding element of xmm3/m128 while shifting in 0s.                            |
| `VEX.256.66.0F38.W0 45 /r`  | `VPSRLVD ymm1, ymm2, ymm3/m256`                 | AVX2                              | Shift doublewords in ymm2 right by amount specified in the corresponding element of ymm3/m256 while shifting in 0s.                            |
| `EVEX.128.66.0F38.W0 45 /r` | `VPSRLVD xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift doublewords in xmm2 right by amount specified in the corresponding element of xmm3/m128/m32bcst while shifting in 0s using writemask k1. |
| `EVEX.256.66.0F38.W0 45 /r` | `VPSRLVD ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift doublewords in ymm2 right by amount specified in the corresponding element of ymm3/m256/m32bcst while shifting in 0s using writemask k1. |
| `EVEX.512.66.0F38.W0 45 /r` | `VPSRLVD zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Shift doublewords in zmm2 right by amount specified in the corresponding element of zmm3/m512/m32bcst while shifting in 0s using writemask k1. |

The entry title gives Variable Bit Shift Right Logical; the SDM doesn't spell out the P, which its
packed-integer instructions carry (Packed Shuffle Bytes, Packed Absolute Value). The `V` stands for
the VEX prefix: "If the VEX prefix is present all the operands are valid and the mnemonic is usually
prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Each element has its own shift count. A count above 31 gives 0.

For `vpsrlvd ymm1, ymm2, ymm3`, doubleword 0 on the right, `ymm2` and `ymm1` in hex and the counts
in `ymm3` in decimal:

```
ymm2   00000001 abcdef01 80000000 7fffffff 000000f0 ffffffff 80000001 12345678
ymm3        100        8       33        0       32       31        1        4
      ------------------------------------------------------------------------
ymm1   00000000 00abcdef 00000000 7fffffff 00000000 00000001 40000000 01234567
```

The vacated bits are 0 whatever the sign: 80000001 by 1 gives 40000000 where
[`vpsravd`](vpsravd.md) gives c0000000. Doublewords 3, 5 and 7 have counts of 32 or more and
become 0.

## Related

- [`vpsrlvq`](vpsrlvq.md) -- the quadword version.
- [`vpsravd`](vpsravd.md) -- shifts in sign bits.
- [`vpsllvd`](vpsllvd.md) -- shifts left by per-element counts.
- [`vpsrld`](vpsrld.md) -- shifts every element by one count.
