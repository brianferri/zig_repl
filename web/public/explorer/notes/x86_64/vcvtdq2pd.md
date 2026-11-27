# `vcvtdq2pd` -- **V**EX-Encoded **C**on**v**er**t** Packed **D**oubleword Integers to (**2**) **P**acked **D**ouble Precision Floating-Point Values

[CVTDQ2PD -- Convert Packed Doubleword Integers to Packed Double Precision
Floating-Point Values](sdm/cvtdq2pd.md)

| Opcode                    | Instruction                                 | CPUID                             | Description                                                                                                                                              |
| ------------------------- | ------------------------------------------- | --------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.128.F3.0F.WIG E6 /r` | `VCVTDQ2PD xmm1, xmm2/m64`                  | AVX                               | Convert two packed signed doubleword integers from xmm2/mem to two packed double precision floating-point values in xmm1.                                |
| `VEX.256.F3.0F.WIG E6 /r` | `VCVTDQ2PD ymm1, xmm2/m128`                 | AVX                               | Convert four packed signed doubleword integers from xmm2/mem to four packed double precision floating-point values in ymm1.                              |
| `EVEX.128.F3.0F.W0 E6 /r` | `VCVTDQ2PD xmm1 {k1}{z}, xmm2/m64/m32bcst`  | (AVX512VL AND AVX512F) OR AVX10.1 | Convert 2 packed signed doubleword integers from xmm2/m64/m32bcst to eight packed double precision floating-point values in xmm1 with writemask k1.      |
| `EVEX.256.F3.0F.W0 E6 /r` | `VCVTDQ2PD ymm1 {k1}{z}, xmm2/m128/m32bcst` | (AVX512VL AND AVX512F) OR AVX10.1 | Convert 4 packed signed doubleword integers from xmm2/m128/m32bcst to 4 packed double precision floating-point values in ymm1 with writemask k1.         |
| `EVEX.512.F3.0F.W0 E6 /r` | `VCVTDQ2PD zmm1 {k1}{z}, ymm2/m256/m32bcst` | AVX512F OR AVX10.1                | Convert eight packed signed doubleword integers from ymm2/m256/m32bcst to eight packed double precision floating-point values in zmm1 with writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5). The SDM doesn't spell out the `Q` of `DQ`.

For `vcvtdq2pd ymm1, xmm2`, each value drawn across the bytes it occupies, byte 0 on the right:

```
xmm2                                    -40000       3       2      -1
      ----------------------------------------------------------------
ymm1            -40000               3               2              -1
```

The four doublewords of xmm2 widen into the four doubles that fill ymm1.

## Related

- [`cvtdq2pd`](cvtdq2pd.md) -- the legacy SSE2 form.
- [`vcvtdq2ps`](vcvtdq2ps.md) -- converts to single precision.
- [`vcvtpd2dq`](vcvtpd2dq.md) -- converts back, rounding.
- [`vcvttpd2dq`](vcvttpd2dq.md) -- converts back, truncating.
