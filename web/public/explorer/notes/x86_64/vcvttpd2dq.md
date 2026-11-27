# `vcvttpd2dq` -- **V**EX-Encoded **C**on**v**er**t** with **T**runcation **P**acked **D**ouble Precision Floating-Point Values to (**2**) Packed **D**oubleword Integers

[CVTTPD2DQ -- Convert with Truncation Packed Double Precision Floating-Point Values to
Packed Doubleword Integers](sdm/cvttpd2dq.md)

| Opcode                    | Instruction                                        | CPUID                             | Description                                                                                                                                                            |
| ------------------------- | -------------------------------------------------- | --------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG E6 /r` | `VCVTTPD2DQ xmm1, xmm2/m128`                       | AVX                               | Convert two packed double precision floating-point values in xmm2/mem to two signed doubleword integers in xmm1 using truncation.                                      |
| `VEX.256.66.0F.WIG E6 /r` | `VCVTTPD2DQ xmm1, ymm2/m256`                       | AVX                               | Convert four packed double precision floating-point values in ymm2/mem to four signed doubleword integers in xmm1 using truncation.                                    |
| `EVEX.128.66.0F.W1 E6 /r` | `VCVTTPD2DQ xmm1 {k1}{z}, xmm2/m128/m64bcst`       | (AVX512VL AND AVX512F) OR AVX10.1 | Convert two packed double precision floating-point values in xmm2/m128/m64bcst to two signed doubleword integers in xmm1 using truncation subject to writemask k1.     |
| `EVEX.256.66.0F.W1 E6 /r` | `VCVTTPD2DQ xmm1 {k1}{z}, ymm2/m256/m64bcst`       | (AVX512VL AND AVX512F) OR AVX10.1 | Convert four packed double precision floating-point values in ymm2/m256/m64bcst to four signed doubleword integers in xmm1 using truncation subject to writemask k1.   |
| `EVEX.512.66.0F.W1 E6 /r` | `VCVTTPD2DQ ymm1 {k1}{z}, zmm2/m512/m64bcst {sae}` | AVX512F OR AVX10.1                | Convert eight packed double precision floating-point values in zmm2/m512/m64bcst to eight signed doubleword integers in ymm1 using truncation subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM doesn't spell out the `Q` of `DQ`.

The entry says "When a conversion is inexact, a truncated (round toward zero) value is
returned."

For `vcvttpd2dq xmm1, ymm2`, xmm1 drawn as the low half of ymm1, each value drawn across the bytes
it occupies, byte 0 on the right:

```
ymm2               3.5            -2.5             1.5             0.5
      ----------------------------------------------------------------
ymm1         0       0       0       0       3      -2       1       0
```

Four doubles narrow to four doublewords in xmm1, each rounded toward zero, and bits 255:128 of ymm1
are zeroed.

## Related

- [`cvttpd2dq`](cvttpd2dq.md) -- the legacy SSE2 form.
- [`vcvtpd2dq`](vcvtpd2dq.md) -- rounds with the MXCSR rounding control.
- [`vcvttps2dq`](vcvttps2dq.md) -- truncates single precision values.
- [`vcvtdq2pd`](vcvtdq2pd.md) -- converts back.
