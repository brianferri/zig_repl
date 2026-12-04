# `vminps` -- **V**EX-Encoded **Min**imum of **P**acked **S**ingle Precision Floating-Point Values

[MINPS -- Minimum of Packed Single Precision Floating-Point Values](sdm/minps.md)

## Opcodes

| Opcode                 | Instruction                                         | CPUID                             | Description                                                                                                                                           |
| ---------------------- | --------------------------------------------------- | --------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.0F.WIG 5D /r` | `VMINPS xmm1, xmm2, xmm3/m128`                      | AVX                               | Return the minimum single precision floating-point values between xmm2 and xmm3/mem.                                                                  |
| `VEX.256.0F.WIG 5D /r` | `VMINPS ymm1, ymm2, ymm3/m256`                      | AVX                               | Return the minimum single double precision floating-point values between ymm2 and ymm3/mem.                                                           |
| `EVEX.128.0F.W0 5D /r` | `VMINPS xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Return the minimum packed single precision floating-point values between xmm2 and xmm3/m128/m32bcst and store result in xmm1 subject to writemask k1. |
| `EVEX.256.0F.W0 5D /r` | `VMINPS ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Return the minimum packed single precision floating-point values between ymm2 and ymm3/m256/m32bcst and store result in ymm1 subject to writemask k1. |
| `EVEX.512.0F.W0 5D /r` | `VMINPS zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst{sae}` | AVX512F OR AVX10.1                | Return the minimum packed single precision floating-point values between zmm2 and zmm3/m512/m32bcst and store result in zmm1 subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vminps ymm1, ymm2, ymm3`, lane 0 on the right:

```
lane             7     6     5     4     3     2     1     0
ymm2             1    -1     2    -2     0     5   NaN     7
ymm3            -1     1    -2     2    -0   NaN     6     8
            ------------------------------------------------
ymm1            -1    -1    -2    -2    -0   NaN     6     7
```

Lanes 0 and 4 to 7 return the smaller value. Lanes 1 and 2 each contain a NaN and lane 3 compares
two zeros: all three return the `ymm3` value.

## Related

- [`minps`](minps.md) -- the legacy SSE form.
- [`vminpd`](vminpd.md) -- returns the minimum double precision values.
- [`vminss`](vminss.md) -- returns the minimum of the lowest elements.
- [`vmaxps`](vmaxps.md) -- returns the maximum.
