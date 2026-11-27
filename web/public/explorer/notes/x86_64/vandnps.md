# `vandnps` -- **V**EX-Encoded Bitwise Logical **AND** **N**OT of **P**acked **S**ingle Precision Floating-Point Values

[ANDNPS -- Bitwise Logical AND NOT of Packed Single Precision Floating-Point Values](sdm/andnps.md)

## Opcodes

| Opcode                 | Instruction                                     | CPUID                              | Description                                                                                                                            |
| ---------------------- | ----------------------------------------------- | ---------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.0F 55 /r`     | `VANDNPS xmm1, xmm2, xmm3/m128`                 | AVX                                | Return the bitwise logical AND NOT of packed single precision floating-point values in xmm2 and xmm3/mem.                              |
| `VEX.256.0F 55 /r`     | `VANDNPS ymm1, ymm2, ymm3/m256`                 | AVX                                | Return the bitwise logical AND NOT of packed single precision floating-point values in ymm2 and ymm3/mem.                              |
| `EVEX.128.0F.W0 55 /r` | `VANDNPS xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst` | (AVX512VL AND AVX512DQ) OR AVX10.1 | Return the bitwise logical AND of packed single precision floating-point values in xmm2 and xmm3/m128/m32bcst subject to writemask k1. |
| `EVEX.256.0F.W0 55 /r` | `VANDNPS ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst` | (AVX512VL AND AVX512DQ) OR AVX10.1 | Return the bitwise logical AND of packed single precision floating-point values in ymm2 and ymm3/m256/m32bcst subject to writemask k1. |
| `EVEX.512.0F.W0 55 /r` | `VANDNPS zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst` | AVX512DQ OR AVX10.1                | Return the bitwise logical AND of packed single precision floating-point values in zmm2 and zmm3/m512/m32bcst subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

The EVEX rows' descriptions say "AND" where the entry title and the VEX rows say "AND NOT"; the
SDM prints them that way.

For `vandnps ymm1, ymm2, ymm3` with only the sign bit set in each lane of `ymm2`, the register
rows in hex and the `(value)` rows giving the single precision values they encode, lane 0 on the
right, `ymm2` is inverted before the AND:

```
lane                    7         6         5         4         3         2         1         0
ymm2             80000000  80000000  80000000  80000000  80000000  80000000  80000000  80000000
NOT ymm2         7fffffff  7fffffff  7fffffff  7fffffff  7fffffff  7fffffff  7fffffff  7fffffff
ymm3             c0c00000  3e800000  3f800000  80000000  40400000  bf000000  40000000  bfc00000
ymm3 (value)           -6      0.25         1        -0         3      -0.5         2      -1.5
               --------------------------------------------------------------------------------
ymm1             40c00000  3e800000  3f800000  00000000  40400000  3f000000  40000000  3fc00000
ymm1 (value)            6      0.25         1         0         3       0.5         2       1.5
```

The inverted sign mask clears each sign bit of `ymm3`; `ymm2` itself stays as it was.

## Related

- [`andnps`](andnps.md) -- the legacy SSE form.
- [`vandps`](vandps.md) -- ANDs the two sources as they are.
- [`vandnpd`](vandnpd.md) -- the double precision form.
- [`vpandn`](vpandn.md) -- the integer form.
