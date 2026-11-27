# `vsqrtpd` -- **V**EX-Encoded **Sq**uare **R**oo**t** of **P**acked **D**ouble Precision Floating-Point Values

[SQRTPD -- Square Root of Double Precision Floating-Point Values](sdm/sqrtpd.md)

| Opcode                    | Instruction                                   | CPUID                             | Description                                                                                                                                            |
| ------------------------- | --------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.66.0F.WIG 51 /r` | `VSQRTPD xmm1, xmm2/m128`                     | AVX                               | Computes Square Roots of the packed double precision floating-point values in xmm2/m128 and stores the result in xmm1.                                 |
| `VEX.256.66.0F.WIG 51 /r` | `VSQRTPD ymm1, ymm2/m256`                     | AVX                               | Computes Square Roots of the packed double precision floating-point values in ymm2/m256 and stores the result in ymm1.                                 |
| `EVEX.128.66.0F.W1 51 /r` | `VSQRTPD xmm1 {k1}{z}, xmm2/m128/m64bcst`     | (AVX512VL AND AVX512F) OR AVX10.1 | Computes Square Roots of the packed double precision floating-point values in xmm2/m128/m64bcst and stores the result in xmm1 subject to writemask k1. |
| `EVEX.256.66.0F.W1 51 /r` | `VSQRTPD ymm1 {k1}{z}, ymm2/m256/m64bcst`     | (AVX512VL AND AVX512F) OR AVX10.1 | Computes Square Roots of the packed double precision floating-point values in ymm2/m256/m64bcst and stores the result in ymm1 subject to writemask k1. |
| `EVEX.512.66.0F.W1 51 /r` | `VSQRTPD zmm1 {k1}{z}, zmm2/m512/m64bcst{er}` | AVX512F OR AVX10.1                | Computes Square Roots of the packed double precision floating-point values in zmm2/m512/m64bcst and stores the result in zmm1 subject to writemask k1. |

The `V` stands for its VEX prefix: "If the VEX prefix is present all the operands are valid and the
mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The entry title and the rows' description, "the packed double precision
floating-point values", give the rest.

For `vsqrtpd ymm1, ymm2`, lane 0 on the right:

```
lane                3        2        1        0
ymm2             6.25  1000000   0.5625       49
            ------------------------------------
ymm1              2.5     1000     0.75        7
```

Each of the four lanes takes the square root of its `ymm2` value; `ymm2` stays as it was.

## Related

- [`sqrtpd`](sqrtpd.md) -- the legacy SSE2 form.
- [`vsqrtps`](vsqrtps.md) -- the single precision form.
- [`vsqrtsd`](vsqrtsd.md) -- computes the square root of only the low element.
