# `vmaxpd` -- **V**EX-Encoded **Max**imum of **P**acked **D**ouble Precision Floating-Point Values

[MAXPD -- Maximum of Packed Double Precision Floating-Point Values](sdm/maxpd.md)

## Opcodes

| Opcode                    | Instruction                                         | CPUID                             | Description                                                                                                                                           |
| ------------------------- | --------------------------------------------------- | --------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 5F /r` | `VMAXPD xmm1, xmm2, xmm3/m128`                      | AVX                               | Return the maximum double precision floating-point values between xmm2 and xmm3/m128.                                                                 |
| `VEX.256.66.0F.WIG 5F /r` | `VMAXPD ymm1, ymm2, ymm3/m256`                      | AVX                               | Return the maximum packed double precision floating-point values between ymm2 and ymm3/m256.                                                          |
| `EVEX.128.66.0F.W1 5F /r` | `VMAXPD xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Return the maximum packed double precision floating-point values between xmm2 and xmm3/m128/m64bcst and store result in xmm1 subject to writemask k1. |
| `EVEX.256.66.0F.W1 5F /r` | `VMAXPD ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Return the maximum packed double precision floating-point values between ymm2 and ymm3/m256/m64bcst and store result in ymm1 subject to writemask k1. |
| `EVEX.512.66.0F.W1 5F /r` | `VMAXPD zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst{sae}` | AVX512F OR AVX10.1                | Return the maximum packed double precision floating-point values between zmm2 and zmm3/m512/m64bcst and store result in zmm1 subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vmaxpd ymm1, ymm2, ymm3`, lane 0 on the right:

```
lane             3     2     1     0
ymm2             6    -0   NaN    -3
ymm3             2     0     1    -4
            ------------------------
ymm1             6     0     1    -3
```

Lanes 0 and 3 return the larger value. Lane 1 contains a NaN and lane 2 compares two zeros: both
return the `ymm3` value.

## Related

- [`maxpd`](maxpd.md) -- the legacy SSE2 form.
- [`vmaxps`](vmaxps.md) -- returns the maximum single precision values.
- [`vmaxsd`](vmaxsd.md) -- returns the maximum of the lowest elements.
- [`vminpd`](vminpd.md) -- returns the minimum.
