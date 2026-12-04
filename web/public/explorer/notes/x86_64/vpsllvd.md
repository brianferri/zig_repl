# `vpsllvd` -- **V**EX **P**acked **S**hift **L**eft **L**ogical, **V**ariable, **D**oublewords

[VPSLLVW/VPSLLVD/VPSLLVQ -- Variable Bit Shift Left Logical](sdm/vpsllvw.md)

## Opcodes

| Opcode                      | Instruction                                     | CPUID                             | Description                                                                                                                                   |
| --------------------------- | ----------------------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.W0 47 /r`  | `VPSLLVD xmm1, xmm2, xmm3/m128`                 | AVX2                              | Shift doublewords in xmm2 left by amount specified in the corresponding element of xmm3/m128 while shifting in 0s.                            |
| `VEX.256.66.0F38.W0 47 /r`  | `VPSLLVD ymm1, ymm2, ymm3/m256`                 | AVX2                              | Shift doublewords in ymm2 left by amount specified in the corresponding element of ymm3/m256 while shifting in 0s.                            |
| `EVEX.128.66.0F38.W0 47 /r` | `VPSLLVD xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift doublewords in xmm2 left by amount specified in the corresponding element of xmm3/m128/m32bcst while shifting in 0s using writemask k1. |
| `EVEX.256.66.0F38.W0 47 /r` | `VPSLLVD ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift doublewords in ymm2 left by amount specified in the corresponding element of ymm3/m256/m32bcst while shifting in 0s using writemask k1. |
| `EVEX.512.66.0F38.W0 47 /r` | `VPSLLVD zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Shift doublewords in zmm2 left by amount specified in the corresponding element of zmm3/m512/m32bcst while shifting in 0s using writemask k1. |

The entry title gives Variable Bit Shift Left Logical; the SDM doesn't spell out the P, which its
packed-integer instructions carry (Packed Shuffle Bytes, Packed Absolute Value). The `V` stands for
the VEX prefix: "If the VEX prefix is present all the operands are valid and the mnemonic is usually
prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Each element has its own shift count. A count above 31 gives 0.

For `vpsllvd ymm1, ymm2, ymm3`, doubleword 0 on the right, `ymm2` and `ymm1` in hex and the counts
in `ymm3` in decimal:

```
ymm2   00000001 abcdef01 80000000 7fffffff 000000f0 ffffffff 80000001 12345678
ymm3        100        8       33        0       32       31        1        4
      ------------------------------------------------------------------------
ymm1   00000000 cdef0100 00000000 7fffffff 00000000 80000000 00000002 23456780
```

Doubleword 2 shifts by 31 and is left with only its lowest bit, now at the top; doublewords 3, 5
and 7 have counts of 32 or more and become 0.

## Related

- [`vpsllvq`](vpsllvq.md) -- the quadword version.
- [`vpsrlvd`](vpsrlvd.md), [`vpsravd`](vpsravd.md) -- shift right by per-element counts.
- [`vpslld`](vpslld.md) -- shifts every element by one count.
