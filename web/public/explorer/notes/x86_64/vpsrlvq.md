# `vpsrlvq` -- **V**EX **P**acked **S**hift **R**ight **L**ogical, **V**ariable, **Q**uadwords

[VPSRLVW/VPSRLVD/VPSRLVQ -- Variable Bit Shift Right Logical](sdm/vpsrlvw.md)

## Opcodes

| Opcode                      | Instruction                                     | CPUID                             | Description                                                                                                                                  |
| --------------------------- | ----------------------------------------------- | --------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.W1 45 /r`  | `VPSRLVQ xmm1, xmm2, xmm3/m128`                 | AVX2                              | Shift quadwords in xmm2 right by amount specified in the corresponding element of xmm3/m128 while shifting in 0s.                            |
| `VEX.256.66.0F38.W1 45 /r`  | `VPSRLVQ ymm1, ymm2, ymm3/m256`                 | AVX2                              | Shift quadwords in ymm2 right by amount specified in the corresponding element of ymm3/m256 while shifting in 0s.                            |
| `EVEX.128.66.0F38.W1 45 /r` | `VPSRLVQ xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift quadwords in xmm2 right by amount specified in the corresponding element of xmm3/m128/m64bcst while shifting in 0s using writemask k1. |
| `EVEX.256.66.0F38.W1 45 /r` | `VPSRLVQ ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift quadwords in ymm2 right by amount specified in the corresponding element of ymm3/m256/m64bcst while shifting in 0s using writemask k1. |
| `EVEX.512.66.0F38.W1 45 /r` | `VPSRLVQ zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst` | AVX512F OR AVX10.1                | Shift quadwords in zmm2 right by amount specified in the corresponding element of zmm3/m512/m64bcst while shifting in 0s using writemask k1. |

The entry title gives Variable Bit Shift Right Logical; the SDM doesn't spell out the P, which its
packed-integer instructions carry (Packed Shuffle Bytes, Packed Absolute Value). The `V` stands for
the VEX prefix: "If the VEX prefix is present all the operands are valid and the mnemonic is usually
prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Each element has its own shift count. A count above 63 gives 0.

For `vpsrlvq ymm1, ymm2, ymm3`, quadword 0 on the right, `ymm2` and `ymm1` in hex and the counts
in `ymm3` in decimal:

```
ymm2   00000000000000f0 ffffffffffffffff 8000000000000001 123456789abcdef0
ymm3                 63               64                1                4
      --------------------------------------------------------------------
ymm1   0000000000000000 0000000000000000 4000000000000000 0123456789abcdef
```

Quadword 1 shifts by 1 and brings a 0 into the top bit. Quadword 2 has a count of 64 and is
cleared.

## Related

- [`vpsrlvd`](vpsrlvd.md) -- the doubleword version.
- [`vpsllvq`](vpsllvq.md) -- shifts left by per-element counts.
- [`vpsrlq`](vpsrlq.md) -- shifts every element by one count.
