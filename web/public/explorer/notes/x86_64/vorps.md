# `vorps` -- **V**EX-Encoded Bitwise Logical **OR** of **P**acked **S**ingle Precision Floating-Point Values

[ORPS -- Bitwise Logical OR of Packed Single Precision Floating-Point Values](sdm/orps.md)

## Opcodes

| Opcode                 | Instruction                                   | CPUID                              | Description                                                                                                                           |
| ---------------------- | --------------------------------------------- | ---------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.0F 56 /r`     | `VORPS xmm1,xmm2, xmm3/m128`                  | AVX                                | Return the bitwise logical OR of packed single precision floating-point values in xmm2 and xmm3/mem.                                  |
| `VEX.256.0F 56 /r`     | `VORPS ymm1, ymm2, ymm3/m256`                 | AVX                                | Return the bitwise logical OR of packed single precision floating-point values in ymm2 and ymm3/mem.                                  |
| `EVEX.128.0F.W0 56 /r` | `VORPS xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512DQ) OR AVX10.1 | Return the bitwise logical OR of packed single precision floating-point values in xmm2 and xmm3/m128/m32bcst subject to writemask k1. |
| `EVEX.256.0F.W0 56 /r` | `VORPS ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512DQ) OR AVX10.1 | Return the bitwise logical OR of packed single precision floating-point values in ymm2 and ymm3/m256/m32bcst subject to writemask k1. |
| `EVEX.512.0F.W0 56 /r` | `VORPS zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512DQ OR AVX10.1                | Return the bitwise logical OR of packed single precision floating-point values in zmm2 and zmm3/m512/m32bcst subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vorps ymm1, ymm2, ymm3` with only the sign bit set in each lane of `ymm3`, the register rows
in hex and the `(value)` rows giving the single precision values they encode, lane 0 on the right:

```
lane                    7         6         5         4         3         2         1         0
ymm2 (value)           -6      0.25         1        -0         3      -0.5         2      -1.5
ymm2             c0c00000  3e800000  3f800000  80000000  40400000  bf000000  40000000  bfc00000
ymm3             80000000  80000000  80000000  80000000  80000000  80000000  80000000  80000000
               --------------------------------------------------------------------------------
ymm1             c0c00000  be800000  bf800000  80000000  c0400000  bf000000  c0000000  bfc00000
ymm1 (value)           -6     -0.25        -1        -0        -3      -0.5        -2      -1.5
```

Setting each sign bit makes every lane negative, and the sources stay as they were.

## Related

- [`orps`](orps.md) -- the legacy SSE form.
- [`vorpd`](vorpd.md) -- the same bitwise OR on double precision values.
- [`vandps`](vandps.md) -- bitwise AND.
- [`vxorps`](vxorps.md) -- bitwise XOR.
- [`vpor`](vpor.md) -- bitwise OR of integer values.
