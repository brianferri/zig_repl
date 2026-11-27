# `vcvttps2dq` -- **V**EX-Encoded **C**on**v**er**t** With **T**runcation **P**acked **S**ingle Precision Floating-Point Values to (**2**) Packed Signed **D**oubleword Integer Values

[CVTTPS2DQ -- Convert With Truncation Packed Single Precision Floating-Point Values to
Packed Signed Doubleword Integer Values](sdm/cvttps2dq.md)

| Opcode                    | Instruction                                        | CPUID            | Description                                                                                                                                                                       |
| ------------------------- | -------------------------------------------------- | ---------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.F3.0F.WIG 5B /r` | `VCVTTPS2DQ xmm1, xmm2/m128`                       | AVX              | Convert four packed single precision floating-point values from xmm2/mem to four packed signed doubleword values in xmm1 using truncation.                                        |
| `VEX.256.F3.0F.WIG 5B /r` | `VCVTTPS2DQ ymm1, ymm2/m256`                       | AVX              | Convert eight packed single precision floating-point values from ymm2/mem to eight packed signed doubleword values in ymm1 using truncation.                                      |
| `EVEX.128.F3.0F.W0 5B /r` | `VCVTTPS2DQ xmm1 {k1}{z}, xmm2/m128/m32bcst`       | AVX512VL AVX512F | Convert four packed single precision floating-point values from xmm2/m128/m32bcst to four packed signed doubleword values in xmm1 using truncation subject to writemask k1.       |
| `EVEX.256.F3.0F.W0 5B /r` | `VCVTTPS2DQ ymm1 {k1}{z}, ymm2/m256/m32bcst`       | AVX512VL AVX512F | Convert eight packed single precision floating-point values from ymm2/m256/m32bcst to eight packed signed doubleword values in ymm1 using truncation subject to writemask k1.     |
| `EVEX.512.F3.0F.W0 5B /r` | `VCVTTPS2DQ zmm1 {k1}{z}, zmm2/m512/m32bcst {sae}` | AVX512F          | Convert sixteen packed single precision floating-point values from zmm2/m512/m32bcst to sixteen packed signed doubleword values in zmm1 using truncation subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM doesn't spell out the `Q` of `DQ`.

The entry says "When a conversion is inexact, a truncated (round toward zero) value is
returned."

For `vcvttps2dq ymm1, ymm2`, dword 0 on the right:

```
lane        7      6      5      4      3      2      1      0
ymm2     -3.5   -2.5   -1.5   -0.5    3.5    2.5    1.5    0.5
      --------------------------------------------------------
ymm1       -3     -2     -1      0      3      2      1      0
```

Every lane drops its fraction, rounding toward zero.

## Related

- [`cvttps2dq`](cvttps2dq.md) -- the legacy SSE2 form.
- [`vcvtps2dq`](vcvtps2dq.md) -- rounds with the MXCSR rounding control.
- [`vcvttpd2dq`](vcvttpd2dq.md) -- truncates double precision values.
- [`vcvtdq2ps`](vcvtdq2ps.md) -- converts back.
