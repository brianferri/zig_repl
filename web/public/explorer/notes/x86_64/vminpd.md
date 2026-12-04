# `vminpd` -- **V**EX-Encoded **Min**imum of **P**acked **D**ouble Precision Floating-Point Values

[MINPD -- Minimum of Packed Double Precision Floating-Point Values](sdm/minpd.md)

## Opcodes

| Opcode                    | Instruction                                         | CPUID                             | Description                                                                                                                                           |
| ------------------------- | --------------------------------------------------- | --------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 5D /r` | `VMINPD xmm1, xmm2, xmm3/m128`                      | AVX                               | Return the minimum double precision floating-point values between xmm2 and xmm3/mem.                                                                  |
| `VEX.256.66.0F.WIG 5D /r` | `VMINPD ymm1, ymm2, ymm3/m256`                      | AVX                               | Return the minimum packed double precision floating-point values between ymm2 and ymm3/mem.                                                           |
| `EVEX.128.66.0F.W1 5D /r` | `VMINPD xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Return the minimum packed double precision floating-point values between xmm2 and xmm3/m128/m64bcst and store result in xmm1 subject to writemask k1. |
| `EVEX.256.66.0F.W1 5D /r` | `VMINPD ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Return the minimum packed double precision floating-point values between ymm2 and ymm3/m256/m64bcst and store result in ymm1 subject to writemask k1. |
| `EVEX.512.66.0F.W1 5D /r` | `VMINPD zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst{sae}` | AVX512F OR AVX10.1                | Return the minimum packed double precision floating-point values between zmm2 and zmm3/m512/m64bcst and store result in zmm1 subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vminpd ymm1, ymm2, ymm3`, lane 0 on the right:

```
lane             3     2     1     0
ymm2             0     2    -8   NaN
ymm3            -0     3    -9     1
            ------------------------
ymm1            -0     2    -9     1
```

Lanes 1 and 2 return the smaller value. Lane 0 contains a NaN and lane 3 compares two zeros: both
return the `ymm3` value.

## Related

- [`minpd`](minpd.md) -- the legacy SSE2 form.
- [`vminps`](vminps.md) -- returns the minimum single precision values.
- [`vminsd`](vminsd.md) -- returns the minimum of the lowest elements.
- [`vmaxpd`](vmaxpd.md) -- returns the maximum.
