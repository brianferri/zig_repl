# `vcvtps2dq` -- **V**EX-Encoded **C**on**v**er**t** **P**acked **S**ingle Precision Floating-Point Values to (**2**) Packed Signed **D**oubleword Integer Values

[CVTPS2DQ -- Convert Packed Single Precision Floating-Point Values to Packed Signed
Doubleword Integer Values](sdm/cvtps2dq.md)

| Opcode                    | Instruction                                      | CPUID                             | Description                                                                                                                                                      |
| ------------------------- | ------------------------------------------------ | --------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 5B /r` | `VCVTPS2DQ xmm1, xmm2/m128`                      | AVX                               | Convert four packed single precision floating-point values from xmm2/mem to four packed signed doubleword values in xmm1.                                        |
| `VEX.256.66.0F.WIG 5B /r` | `VCVTPS2DQ ymm1, ymm2/m256`                      | AVX                               | Convert eight packed single precision floating-point values from ymm2/mem to eight packed signed doubleword values in ymm1.                                      |
| `EVEX.128.66.0F.W0 5B /r` | `VCVTPS2DQ xmm1 {k1}{z}, xmm2/m128/m32bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Convert four packed single precision floating-point values from xmm2/m128/m32bcst to four packed signed doubleword values in xmm1 subject to writemask k1.       |
| `EVEX.256.66.0F.W0 5B /r` | `VCVTPS2DQ ymm1 {k1}{z}, ymm2/m256/m32bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Convert eight packed single precision floating-point values from ymm2/m256/m32bcst to eight packed signed doubleword values in ymm1 subject to writemask k1.     |
| `EVEX.512.66.0F.W0 5B /r` | `VCVTPS2DQ zmm1 {k1}{z}, zmm2/m512/m32bcst {er}` | AVX512F OR AVX10.1                | Convert sixteen packed single precision floating-point values from zmm2/m512/m32bcst to sixteen packed signed doubleword values in zmm1 subject to writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM doesn't spell out the `Q` of `DQ`.

The entry says an inexact result "is rounded according to the rounding control bits in the
MXCSR".

For `vcvtps2dq ymm1, ymm2` under MXCSR's reset value (1F80H), which rounds to nearest even, dword 0
on the right:

```
lane        7      6      5      4      3      2      1      0
ymm2     -3.5   -2.5   -1.5   -0.5    3.5    2.5    1.5    0.5
      --------------------------------------------------------
ymm1       -4     -2     -2      0      4      2      2      0
```

Every value sits halfway between two integers and goes to the even one.

## Related

- [`cvtps2dq`](cvtps2dq.md) -- the legacy SSE2 form.
- [`vcvttps2dq`](vcvttps2dq.md) -- truncates.
- [`vcvtdq2ps`](vcvtdq2ps.md) -- converts back.
- [`vcvtpd2dq`](vcvtpd2dq.md) -- converts double precision values.
