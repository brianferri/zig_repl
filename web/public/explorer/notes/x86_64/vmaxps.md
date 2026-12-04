# `vmaxps` -- **V**EX-Encoded **Max**imum of **P**acked **S**ingle Precision Floating-Point Values

[MAXPS -- Maximum of Packed Single Precision Floating-Point Values](sdm/maxps.md)

## Opcodes

| Opcode                 | Instruction                                         | CPUID                             | Description                                                                                                                                           |
| ---------------------- | --------------------------------------------------- | --------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.0F.WIG 5F /r` | `VMAXPS xmm1, xmm2, xmm3/m128`                      | AVX                               | Return the maximum single precision floating-point values between xmm2 and xmm3/mem.                                                                  |
| `VEX.256.0F.WIG 5F /r` | `VMAXPS ymm1, ymm2, ymm3/m256`                      | AVX                               | Return the maximum single precision floating-point values between ymm2 and ymm3/mem.                                                                  |
| `EVEX.128.0F.W0 5F /r` | `VMAXPS xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Return the maximum packed single precision floating-point values between xmm2 and xmm3/m128/m32bcst and store result in xmm1 subject to writemask k1. |
| `EVEX.256.0F.W0 5F /r` | `VMAXPS ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Return the maximum packed single precision floating-point values between ymm2 and ymm3/m256/m32bcst and store result in ymm1 subject to writemask k1. |
| `EVEX.512.0F.W0 5F /r` | `VMAXPS zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst{sae}` | AVX512F OR AVX10.1                | Return the maximum packed single precision floating-point values between zmm2 and zmm3/m512/m32bcst and store result in zmm1 subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vmaxps ymm1, ymm2, ymm3`, lane 0 on the right:

```
lane             7     6     5     4     3     2     1     0
ymm2             1    -1     2    -2     3   NaN     0     4
ymm3            -1     1    -2     2   NaN     3    -0   0.5
            ------------------------------------------------
ymm1             1     1     2     2   NaN     3    -0     4
```

Lanes 0 and 4 to 7 return the larger value. Lane 1 compares two zeros, and lanes 2 and 3 each
contain a NaN: all three return the `ymm3` value.

## Related

- [`maxps`](maxps.md) -- the legacy SSE form.
- [`vmaxpd`](vmaxpd.md) -- returns the maximum double precision values.
- [`vmaxss`](vmaxss.md) -- returns the maximum of the lowest elements.
- [`vminps`](vminps.md) -- returns the minimum.
