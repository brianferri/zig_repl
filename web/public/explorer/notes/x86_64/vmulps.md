# `vmulps` -- **V**EX-Encoded **Mul**tiply **P**acked **S**ingle Precision Floating-Point Values

[MULPS -- Multiply Packed Single Precision Floating-Point Values](sdm/mulps.md)

| Opcode                 | Instruction                                         | CPUID                             | Description                                                                                                     |
| ---------------------- | --------------------------------------------------- | --------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| `VEX.128.0F.WIG 59 /r` | `VMULPS xmm1,xmm2, xmm3/m128`                       | AVX                               | Multiply packed single precision floating-point values in xmm3/m128 with xmm2 and store result in xmm1.         |
| `VEX.256.0F.WIG 59 /r` | `VMULPS ymm1, ymm2, ymm3/m256`                      | AVX                               | Multiply packed single precision floating-point values in ymm3/m256 with ymm2 and store result in ymm1.         |
| `EVEX.128.0F.W0 59 /r` | `VMULPS xmm1 {k1}{z}, xmm2, xmm3/m128/m32bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Multiply packed single precision floating-point values from xmm3/m128/m32bcst to xmm2 and store result in xmm1. |
| `EVEX.256.0F.W0 59 /r` | `VMULPS ymm1 {k1}{z}, ymm2, ymm3/m256/m32bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Multiply packed single precision floating-point values from ymm3/m256/m32bcst to ymm2 and store result in ymm1. |
| `EVEX.512.0F.W0 59 /r` | `VMULPS zmm1 {k1}{z}, zmm2, zmm3/m512/m32bcst {er}` | AVX512F OR AVX10.1                | Multiply packed single precision floating-point values in zmm3/m512/m32bcst with zmm2 and store result in zmm1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vmulps ymm1, ymm2, ymm3`, lane 0 on the right:

```
lane             7     6     5     4     3     2     1     0
ymm2             1     2     3     4     5     6     7     8
ymm3            -1   0.5     2  0.25     4   1.5     0     3
            ------------------------------------------------
ymm1            -1     1     6     1    20     9     0    24
```

All eight lanes multiply on their own. The result goes to `ymm1`, and `ymm2` and `ymm3` stay as they
were.

## Related

- [`mulps`](mulps.md) -- the legacy SSE form.
- [`vmulpd`](vmulpd.md) -- multiplies double precision values.
- [`vmulss`](vmulss.md) -- multiplies only the lowest element.
- [`vdivps`](vdivps.md) -- divides.
- [`vfmadd231ps`](vfmadd231ps.md) -- fused multiply-add.
