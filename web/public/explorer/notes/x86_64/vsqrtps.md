# `vsqrtps` -- **V**EX-Encoded **Sq**uare **R**oo**t** of **P**acked **S**ingle Precision Floating-Point Values

[SQRTPS -- Square Root of Single Precision Floating-Point Values](sdm/sqrtps.md)

| Opcode                 | Instruction                                   | CPUID                             | Description                                                                                                                                            |
| ---------------------- | --------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.0F.WIG 51 /r` | `VSQRTPS xmm1, xmm2/m128`                     | AVX                               | Computes Square Roots of the packed single precision floating-point values in xmm2/m128 and stores the result in xmm1.                                 |
| `VEX.256.0F.WIG 51/r`  | `VSQRTPS ymm1, ymm2/m256`                     | AVX                               | Computes Square Roots of the packed single precision floating-point values in ymm2/m256 and stores the result in ymm1.                                 |
| `EVEX.128.0F.W0 51 /r` | `VSQRTPS xmm1 {k1}{z}, xmm2/m128/m32bcst`     | (AVX512VL AND AVX512F) OR AVX10.1 | Computes Square Roots of the packed single precision floating-point values in xmm2/m128/m32bcst and stores the result in xmm1 subject to writemask k1. |
| `EVEX.256.0F.W0 51 /r` | `VSQRTPS ymm1 {k1}{z}, ymm2/m256/m32bcst`     | (AVX512VL AND AVX512F) OR AVX10.1 | Computes Square Roots of the packed single precision floating-point values in ymm2/m256/m32bcst and stores the result in ymm1 subject to writemask k1. |
| `EVEX.512.0F.W0 51/r`  | `VSQRTPS zmm1 {k1}{z}, zmm2/m512/m32bcst{er}` | AVX512F OR AVX10.1                | Computes Square Roots of the packed single precision floating-point values in zmm2/m512/m32bcst and stores the result in zmm1 subject to writemask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "the packed single precision
floating-point values", give the rest.

For `vsqrtps ymm1, ymm2`, lane 0 on the right:

```
lane             7     6     5     4     3     2     1     0
ymm2             1     4     9    16    25  0.25  2.25     0
            ------------------------------------------------
ymm1             1     2     3     4     5   0.5   1.5     0
```

Each of the eight lanes takes the square root of its `ymm2` value; `ymm2` stays as it was.

## Related

- [`sqrtps`](sqrtps.md) -- the legacy SSE form.
- [`vsqrtpd`](vsqrtpd.md) -- the double precision form.
- [`vsqrtss`](vsqrtss.md) -- computes the square root of only the low element.
