# `vpsravd` -- **V**EX **P**acked **S**hift **R**ight **A**rithmetic, **V**ariable, **D**oublewords

[VPSRAVW/VPSRAVD/VPSRAVQ -- Variable Bit Shift Right Arithmetic](sdm/vpsravw.md)

## Opcodes

| Opcode                      | Instruction                                     | CPUID                             | Description                                                                                                                                           |
| --------------------------- | ----------------------------------------------- | --------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.W0 46 /r`  | `VPSRAVD xmm1, xmm2, xmm3/m128`                 | AVX2                              | Shift doublewords in xmm2 right by amount specified in the corresponding element of xmm3/m128 while shifting in sign bits.                            |
| `VEX.256.66.0F38.W0 46 /r`  | `VPSRAVD ymm1, ymm2, ymm3/m256`                 | AVX2                              | Shift doublewords in ymm2 right by amount specified in the corresponding element of ymm3/m256 while shifting in sign bits.                            |
| `EVEX.128.66.0F38.W0 46 /r` | `VPSRAVD xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift doublewords in xmm2 right by amount specified in the corresponding element of xmm3/m128/m32bcst while shifting in sign bits using writemask k1. |
| `EVEX.256.66.0F38.W0 46 /r` | `VPSRAVD ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift doublewords in ymm2 right by amount specified in the corresponding element of ymm3/m256/m32bcst while shifting in sign bits using writemask k1. |
| `EVEX.512.66.0F38.W0 46 /r` | `VPSRAVD zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512F OR AVX10.1                | Shift doublewords in zmm2 right by amount specified in the corresponding element of zmm3/m512/m32bcst while shifting in sign bits using writemask k1. |

The entry title gives Variable Bit Shift Right Arithmetic; the SDM doesn't spell out the P, which
its packed-integer instructions carry (Packed Shuffle Bytes, Packed Absolute Value). The `V` stands
for the VEX prefix: "If the VEX prefix is present all the operands are valid and the mnemonic is
usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Each element has its own shift count, and the vacated bits copy the sign bit.

For `vpsravd ymm1, ymm2, ymm3`, doubleword 0 on the right, `ymm2` and `ymm1` in hex and the counts
in `ymm3` in decimal:

```
ymm2   00000001 abcdef01 80000000 7fffffff 000000f0 ffffffff 80000001 12345678
ymm3        100        8       33        0       32       31        1        4
      ------------------------------------------------------------------------
ymm1   00000000 ffabcdef ffffffff 7fffffff 00000000 ffffffff c0000000 01234567
```

A count above 31 fills the doubleword with its sign bit: 80000000 by 33 gives ffffffff, and the
positive 000000f0 by 32 and 00000001 by 100 give 0.

## Related

- [`vpsrlvd`](vpsrlvd.md) -- shifts in zeros.
- [`vpsllvd`](vpsllvd.md) -- shifts left by per-element counts.
- [`vpsrad`](vpsrad.md) -- shifts every element by one count.
