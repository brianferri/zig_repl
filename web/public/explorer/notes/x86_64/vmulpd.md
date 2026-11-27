# `vmulpd` -- **V**EX-Encoded **Mul**tiply **P**acked **D**ouble Precision Floating-Point Values

[MULPD -- Multiply Packed Double Precision Floating-Point Values](sdm/mulpd.md)

| Opcode                    | Instruction                                        | CPUID                             | Description                                                                                                     |
| ------------------------- | -------------------------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 59 /r` | `VMULPD xmm1,xmm2, xmm3/m128`                      | AVX                               | Multiply packed double precision floating-point values in xmm3/m128 with xmm2 and store result in xmm1.         |
| `VEX.256.66.0F.WIG 59 /r` | `VMULPD ymm1, ymm2, ymm3/m256`                     | AVX                               | Multiply packed double precision floating-point values in ymm3/m256 with ymm2 and store result in ymm1.         |
| `EVEX.128.66.0F.W1 59 /r` | `VMULPD xmm1 {k1}{z}, xmm2, xmm3/m128/m64bcst`     | (AVX512VL AND AVX512F) OR AVX10.1 | Multiply packed double precision floating-point values from xmm3/m128/m64bcst to xmm2 and store result in xmm1. |
| `EVEX.256.66.0F.W1 59 /r` | `VMULPD ymm1 {k1}{z}, ymm2, ymm3/m256/m64bcst`     | (AVX512VL AND AVX512F) OR AVX10.1 | Multiply packed double precision floating-point values from ymm3/m256/m64bcst to ymm2 and store result in ymm1. |
| `EVEX.512.66.0F.W1 59 /r` | `VMULPD zmm1 {k1}{z}, zmm2, zmm3/m512/m64bcst{er}` | AVX512F OR AVX10.1                | Multiply packed double precision floating-point values in zmm3/m512/m64bcst with zmm2 and store result in zmm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vmulpd ymm1, ymm2, ymm3`, lane 0 on the right:

```
lane             3     2     1     0
ymm2             3  -0.5    12   1.5
ymm3             3     6  0.75    -2
            ------------------------
ymm1             9    -3     9    -3
```

All four lanes multiply on their own. The result goes to `ymm1`, and `ymm2` and `ymm3` stay as they
were.

## Related

- [`mulpd`](mulpd.md) -- the legacy SSE2 form.
- [`vmulps`](vmulps.md) -- multiplies single precision values.
- [`vmulsd`](vmulsd.md) -- multiplies only the lowest element.
- [`vdivpd`](vdivpd.md) -- divides.
- [`vfmadd231pd`](vfmadd231pd.md) -- fused multiply-add.
