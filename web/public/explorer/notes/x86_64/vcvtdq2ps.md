# `vcvtdq2ps` -- **V**EX-Encoded **C**on**v**er**t** Packed **D**oubleword Integers to (**2**) **P**acked **S**ingle Precision Floating-Point Values

[CVTDQ2PS -- Convert Packed Doubleword Integers to Packed Single Precision
Floating-Point Values](sdm/cvtdq2ps.md)

| Opcode                 | Instruction                                      | CPUID                             | Description                                                                                                                                                 |
| ---------------------- | ------------------------------------------------ | --------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.0F.WIG 5B /r` | `VCVTDQ2PS xmm1, xmm2/m128`                      | AVX                               | Convert four packed signed doubleword integers from xmm2/mem to four packed single precision floating-point values in xmm1.                                 |
| `VEX.256.0F.WIG 5B /r` | `VCVTDQ2PS ymm1, ymm2/m256`                      | AVX                               | Convert eight packed signed doubleword integers from ymm2/mem to eight packed single precision floating-point values in ymm1.                               |
| `EVEX.128.0F.W0 5B /r` | `VCVTDQ2PS xmm1 {k1}{z}, xmm2/m128/m32bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Convert four packed signed doubleword integers from xmm2/m128/m32bcst to four packed single precision floating-point values in xmm1with writemask k1.       |
| `EVEX.256.0F.W0 5B /r` | `VCVTDQ2PS ymm1 {k1}{z}, ymm2/m256/m32bcst`      | (AVX512VL AND AVX512F) OR AVX10.1 | Convert eight packed signed doubleword integers from ymm2/m256/m32bcst to eight packed single precision floating-point values in ymm1with writemask k1.     |
| `EVEX.512.0F.W0 5B /r` | `VCVTDQ2PS zmm1 {k1}{z}, zmm2/m512/m32bcst {er}` | AVX512F OR AVX10.1                | Convert sixteen packed signed doubleword integers from zmm2/m512/m32bcst to sixteen packed single precision floating-point values in zmm1with writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM doesn't spell out the `Q` of `DQ`.

For `vcvtdq2ps ymm1, ymm2` under MXCSR's reset value (1F80H), which rounds to nearest even, dword 0
on the right:

```
lane            7          6          5          4          3          2          1          0
ymm2            8         -7          6  -16777219          4          3   16777217          1
      ----------------------------------------------------------------------------------------
ymm1            8         -7          6  -16777220          4          3   16777216          1
```

All eight lanes convert on their own. The two that need more than 24 significant bits round to the
even neighbor.

## Related

- [`cvtdq2ps`](cvtdq2ps.md) -- the legacy SSE2 form.
- [`vcvtdq2pd`](vcvtdq2pd.md) -- converts to double precision.
- [`vcvtps2dq`](vcvtps2dq.md) -- converts back, rounding.
- [`vcvttps2dq`](vcvttps2dq.md) -- converts back, truncating.
