# `vpsllvq` -- **V**EX **P**acked **S**hift **L**eft **L**ogical, **V**ariable, **Q**uadwords

[VPSLLVW/VPSLLVD/VPSLLVQ -- Variable Bit Shift Left Logical](sdm/vpsllvw.md)

## Opcodes

| Opcode                      | Instruction                                     | CPUID                             | Description                                                                                                                                 |
| --------------------------- | ----------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F38.W1 47 /r`  | `VPSLLVQ xmm1, xmm2, xmm3/m128`                 | AVX2                              | Shift quadwords in xmm2 left by amount specified in the corresponding element of xmm3/m128 while shifting in 0s.                            |
| `VEX.256.66.0F38.W1 47 /r`  | `VPSLLVQ ymm1, ymm2, ymm3/m256`                 | AVX2                              | Shift quadwords in ymm2 left by amount specified in the corresponding element of ymm3/m256 while shifting in 0s.                            |
| `EVEX.128.66.0F38.W1 47 /r` | `VPSLLVQ xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift quadwords in xmm2 left by amount specified in the corresponding element of xmm3/m128/m64bcst while shifting in 0s using writemask k1. |
| `EVEX.256.66.0F38.W1 47 /r` | `VPSLLVQ ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Shift quadwords in ymm2 left by amount specified in the corresponding element of ymm3/m256/m64bcst while shifting in 0s using writemask k1. |
| `EVEX.512.66.0F38.W1 47 /r` | `VPSLLVQ zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst` | AVX512F OR AVX10.1                | Shift quadwords in zmm2 left by amount specified in the corresponding element of zmm3/m512/m64bcst while shifting in 0s using writemask k1. |

The entry title gives Variable Bit Shift Left Logical; the SDM doesn't spell out the P, which its
packed-integer instructions carry (Packed Shuffle Bytes, Packed Absolute Value). The `V` stands for
the VEX prefix: "If the VEX prefix is present all the operands are valid and the mnemonic is usually
prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

Each element has its own shift count. A count above 63 gives 0.

For `vpsllvq ymm1, ymm2, ymm3`, quadword 0 on the right, `ymm2` and `ymm1` in hex and the counts
in `ymm3` in decimal:

```
ymm2   00000000000000f0 ffffffffffffffff 8000000000000001 123456789abcdef0
ymm3                 63               64                1                4
      --------------------------------------------------------------------
ymm1   0000000000000000 0000000000000000 0000000000000002 23456789abcdef00
```

Quadword 2 has a count of 64 and becomes 0; quadword 3 shifts by 63, which pushes all of f0's set
bits out.

## Related

- [`vpsllvd`](vpsllvd.md) -- the doubleword version.
- [`vpsrlvq`](vpsrlvq.md) -- shifts right by per-element counts.
- [`vpsllq`](vpsllq.md) -- shifts every element by one count.
