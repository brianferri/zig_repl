# `vcvtps2pd` -- **V**EX-Encoded **C**on**v**er**t** **P**acked **S**ingle Precision Floating-Point Values to (**2**) **P**acked **D**ouble Precision Floating-Point Values

[CVTPS2PD -- Convert Packed Single Precision Floating-Point Values to Packed Double
Precision Floating-Point Values](sdm/cvtps2pd.md)

| Opcode                 | Instruction                                       | CPUID                             | Description                                                                                                                                                        |
| ---------------------- | ------------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `VEX.128.0F.WIG 5A /r` | `VCVTPS2PD xmm1, xmm2/m64`                        | AVX                               | Convert two packed single precision floating-point values in xmm2/m64 to two packed double precision floating-point values in xmm1.                                |
| `VEX.256.0F.WIG 5A /r` | `VCVTPS2PD ymm1, xmm2/m128`                       | AVX                               | Convert four packed single precision floating-point values in xmm2/m128 to four packed double precision floating-point values in ymm1.                             |
| `EVEX.128.0F.W0 5A /r` | `VCVTPS2PD xmm1 {k1}{z}, xmm2/m64/m32bcst`        | (AVX512VL AND AVX512F) OR AVX10.1 | Convert two packed single precision floating-point values in xmm2/m64/m32bcst to packed double precision floating-point values in xmm1 with writemask k1.          |
| `EVEX.256.0F.W0 5A /r` | `VCVTPS2PD ymm1 {k1}{z}, xmm2/m128/m32bcst`       | (AVX512VL AND AVX512F) OR AVX10.1 | Convert four packed single precision floating-point values in xmm2/m128/m32bcst to packed double precision floating-point values in ymm1 with writemask k1.        |
| `EVEX.512.0F.W0 5A /r` | `VCVTPS2PD zmm1 {k1}{z}, ymm2/m256/m32bcst {sae}` | AVX512F OR AVX10.1                | Convert eight packed single precision floating-point values in ymm2/m256/b32bcst to eight packed double precision floating-point values in zmm1 with writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vcvtps2pd ymm1, xmm2`, each value drawn across the bytes it occupies, byte 0 on the right:

```
xmm2                                       7.5      -2    1.25    -0.5
      ----------------------------------------------------------------
ymm1               7.5              -2            1.25            -0.5
```

The four floats of xmm2 widen into the four doubles that fill ymm1.

## Related

- [`cvtps2pd`](cvtps2pd.md) -- the legacy SSE2 form.
- [`vcvtpd2ps`](vcvtpd2ps.md) -- converts back.
- [`vcvtss2sd`](vcvtss2sd.md) -- converts only the lowest element.
