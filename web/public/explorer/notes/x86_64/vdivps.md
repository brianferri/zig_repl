# `vdivps` -- **V**EX-Encoded **Div**ide **P**acked **S**ingle Precision Floating-Point Values

[DIVPS -- Divide Packed Single Precision Floating-Point Values](sdm/divps.md)

| Opcode                 | Instruction                                        | CPUID                             | Description                                                                                                                                                                           |
| ---------------------- | -------------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.0F.WIG 5E /r` | `VDIVPS xmm1, xmm2, xmm3/m128`                     | AVX                               | Divide packed single precision floating-point values in xmm2 by packed single precision floating-point values in xmm3/mem.                                                            |
| `VEX.256.0F.WIG 5E /r` | `VDIVPS ymm1, ymm2, ymm3/m256`                     | AVX                               | Divide packed single precision floating-point values in ymm2 by packed single precision floating-point values in ymm3/mem.                                                            |
| `EVEX.128.0F.W0 5E /r` | `VDIVPS xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst`     | (AVX512VL AND AVX512F) OR AVX10.1 | Divide packed single precision floating-point values in xmm2 by packed single precision floating-point values in xmm3/m128/m32bcst and write results to xmm1 subject to writemask k1. |
| `EVEX.256.0F.W0 5E /r` | `VDIVPS ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst`     | (AVX512VL AND AVX512F) OR AVX10.1 | Divide packed single precision floating-point values in ymm2 by packed single precision floating-point values in ymm3/m256/m32bcst and write results to ymm1 subject to writemask k1. |
| `EVEX.512.0F.W0 5E /r` | `VDIVPS zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst{er}` | AVX512F OR AVX10.1                | Divide packed single precision floating-point values in zmm2 by packed single precision floating-point values in zmm3/m512/m32bcst and write results to zmm1 subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vdivps ymm1, ymm2, ymm3`, lane 0 on the right:

```
lane             7     6     5     4     3     2     1     0
ymm2             1     2     3     4     5     6     7     8
ymm3             4     4     4     4     2     2     2     2
            ------------------------------------------------
ymm1          0.25   0.5  0.75     1   2.5     3   3.5     4
```

All eight lanes divide the `ymm2` value by the `ymm3` value. The result goes to `ymm1`, and `ymm2`
and `ymm3` stay as they were.

## Related

- [`divps`](divps.md) -- the legacy SSE form.
- [`vdivpd`](vdivpd.md) -- divides double precision values.
- [`vdivss`](vdivss.md) -- divides only the lowest element.
- [`vmulps`](vmulps.md) -- multiplies.
