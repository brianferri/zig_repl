# `vdivpd` -- **V**EX-Encoded **Div**ide **P**acked **D**ouble Precision Floating-Point Values

[DIVPD -- Divide Packed Double Precision Floating-Point Values](sdm/divpd.md)

| Opcode                    | Instruction                                        | CPUID                             | Description                                                                                                                                                                           |
| ------------------------- | -------------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 5E /r` | `VDIVPD xmm1, xmm2, xmm3/m128`                     | AVX                               | Divide packed double precision floating-point values in xmm2 by packed double precision floating-point values in xmm3/mem.                                                            |
| `VEX.256.66.0F.WIG 5E /r` | `VDIVPD ymm1, ymm2, ymm3/m256`                     | AVX                               | Divide packed double precision floating-point values in ymm2 by packed double precision floating-point values in ymm3/mem.                                                            |
| `EVEX.128.66.0F.W1 5E /r` | `VDIVPD xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst`     | (AVX512VL AND AVX512F) OR AVX10.1 | Divide packed double precision floating-point values in xmm2 by packed double precision floating-point values in xmm3/m128/m64bcst and write results to xmm1 subject to writemask k1. |
| `EVEX.256.66.0F.W1 5E /r` | `VDIVPD ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst`     | (AVX512VL AND AVX512F) OR AVX10.1 | Divide packed double precision floating-point values in ymm2 by packed double precision floating-point values in ymm3/m256/m64bcst and write results to ymm1 subject to writemask k1. |
| `EVEX.512.66.0F.W1 5E /r` | `VDIVPD zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst{er}` | AVX512F OR AVX10.1                | Divide packed double precision floating-point values in zmm2 by packed double precision floating-point values in zmm3/m512/m64bcst and write results to zmm1 subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vdivpd ymm1, ymm2, ymm3`, lane 0 on the right:

```
lane               3       2       1       0
ymm2               9      -1     0.5     100
ymm3             0.5       8       4      16
            --------------------------------
ymm1              18  -0.125   0.125    6.25
```

All four lanes divide the `ymm2` value by the `ymm3` value. The result goes to `ymm1`, and `ymm2`
and `ymm3` stay as they were.

## Related

- [`divpd`](divpd.md) -- the legacy SSE2 form.
- [`vdivps`](vdivps.md) -- divides single precision values.
- [`vdivsd`](vdivsd.md) -- divides only the lowest element.
- [`vmulpd`](vmulpd.md) -- multiplies.
