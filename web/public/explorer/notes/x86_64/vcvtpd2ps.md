# `vcvtpd2ps` -- **V**EX-Encoded **C**on**v**er**t** **P**acked **D**ouble Precision Floating-Point Values to (**2**) **P**acked **S**ingle Precision Floating-Point Values

[CVTPD2PS -- Convert Packed Double Precision Floating-Point Values to Packed Single
Precision Floating-Point Values](sdm/cvtpd2ps.md)

| Opcode                    | Instruction                                      | CPUID                             | Description                                                                                                                                                |
| ------------------------- | ------------------------------------------------ | --------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.66.0F.WIG 5A /r` | `VCVTPD2PS xmm1, xmm2/m128`                      | AVX                               | Convert two packed double precision floating-point values in xmm2/mem to two single precision floating-point values in xmm1.                               |
| `VEX.256.66.0F.WIG 5A /r` | `VCVTPD2PS xmm1, ymm2/m256`                      | AVX                               | Convert four packed double precision floating-point values in ymm2/mem to four single precision floating-point values in xmm1.                             |
| `EVEX.128.66.0F.W1 5A /r` | `VCVTPD2PS xmm1 {k1}{z}, xmm2/m128/m64bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Convert two packed double precision floating-point values in xmm2/m128/m64bcst to two single precision floating-point values in xmm1with writemask k1.     |
| `EVEX.256.66.0F.W1 5A /r` | `VCVTPD2PS xmm1 {k1}{z}, ymm2/m256/m64bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Convert four packed double precision floating-point values in ymm2/m256/m64bcst to four single precision floating-point values in xmm1with writemask k1.   |
| `EVEX.512.66.0F.W1 5A /r` | `VCVTPD2PS ymm1 {k1}{z}, zmm2/m512/m64bcst {er}` | AVX512F OR AVX10.1                | Convert eight packed double precision floating-point values in zmm2/m512/m64bcst to eight single precision floating-point values in ymm1with writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

The entry says an inexact result "is rounded according to the rounding control bits in the
MXCSR".

For `vcvtpd2ps xmm1, ymm2`, xmm1 drawn as the low half of ymm1, each value drawn across the bytes it
occupies, byte 0 on the right:

```
ymm2                 4           -0.75             2.5               1
      ----------------------------------------------------------------
ymm1         0       0       0       0       4   -0.75     2.5       1
```

Four doubles narrow to four floats in xmm1, and bits 255:128 of ymm1 are zeroed.

## Related

- [`cvtpd2ps`](cvtpd2ps.md) -- the legacy SSE2 form.
- [`vcvtps2pd`](vcvtps2pd.md) -- converts back.
- [`vcvtsd2ss`](vcvtsd2ss.md) -- converts only the lowest element.
