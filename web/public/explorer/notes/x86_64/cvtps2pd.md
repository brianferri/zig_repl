# `cvtps2pd` -- **C**on**v**er**t** **P**acked **S**ingle Precision Floating-Point Values to (**2**) **P**acked **D**ouble Precision Floating-Point Values

[CVTPS2PD -- Convert Packed Single Precision Floating-Point Values to Packed Double
Precision Floating-Point Values](sdm/cvtps2pd.md)

## Opcodes

| Opcode        | Instruction               | CPUID | Description                                                                                                                         |
| ------------- | ------------------------- | ----- | ----------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 5A /r` | `CVTPS2PD xmm1, xmm2/m64` | SSE2  | Convert two packed single precision floating-point values in xmm2/m64 to two packed double precision floating-point values in xmm1. |

For `cvtps2pd xmm1, xmm2`, each value drawn across the bytes it occupies, byte 0 on the right:

```
xmm2           7.5          -2        1.25        -0.5
      ------------------------------------------------
xmm1                      1.25                    -0.5
```

Only the two low floats are read, and each widens into a double that fills 8 bytes.

## Related

- [`vcvtps2pd`](vcvtps2pd.md) -- the VEX and EVEX forms.
- [`cvtpd2ps`](cvtpd2ps.md) -- converts back.
- [`cvtss2sd`](cvtss2sd.md) -- converts only the low value.
