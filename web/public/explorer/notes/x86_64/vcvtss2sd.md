# `vcvtss2sd` -- **V**EX-Encoded **C**on**v**er**t** **S**calar **S**ingle Precision Floating-Point Value to (**2**) **S**calar **D**ouble Precision Floating-Point Value

[CVTSS2SD -- Convert Scalar Single Precision Floating-Point Value to Scalar Double
Precision Floating-Point Value](sdm/cvtss2sd.md)

| Opcode                     | Instruction                                   | CPUID              | Description                                                                                                                                                     |
| -------------------------- | --------------------------------------------- | ------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `VEX.LIG.F3.0F.WIG 5A /r`  | `VCVTSS2SD xmm1, xmm2, xmm3/m32`              | AVX                | Convert one single precision floating-point value in xmm3/m32 to one double precision floating-point value and merge with high bits of xmm2.                    |
| `EVEX.LLIG.F3.0F.W0 5A /r` | `VCVTSS2SD xmm1 {k1}{z}, xmm2, xmm3/m32{sae}` | AVX512F OR AVX10.1 | Convert one single precision floating-point value in xmm3/m32 to one double precision floating-point value and merge with high bits of xmm2 under writemask k1. |

The entry title names the instruction, and the `V` stands for its VEX prefix: "If the VEX prefix is
present all the operands are valid and the mnemonic is usually prefixed with a "v"" (the [Intel
SDM](https://cdrdv2-public.intel.com/929352/325383-093-sdm-vol-2abcd.pdf), Volume 2D, section
A.2.4.4, page A-5).

For `vcvtss2sd xmm1, xmm2, xmm3`, each value drawn across the bytes it occupies, byte 0 on the
right:

```
xmm2                      7.25                       1
xmm3             8           7           6      -0.375
      ------------------------------------------------
xmm1                      7.25                  -0.375
```

The high double comes from xmm2 and the low one is float 0 of xmm3, widened; the bits above 127 are
zeroed.

## Related

- [`cvtss2sd`](cvtss2sd.md) -- the legacy SSE2 form.
- [`vcvtsd2ss`](vcvtsd2ss.md) -- converts back.
- [`vcvtps2pd`](vcvtps2pd.md) -- converts every element.
