# `cvtss2sd` -- **C**on**v**er**t** **S**calar **S**ingle Precision Floating-Point Value to (**2**) **S**calar **D**ouble Precision Floating-Point Value

[CVTSS2SD -- Convert Scalar Single Precision Floating-Point Value to Scalar Double
Precision Floating-Point Value](sdm/cvtss2sd.md)

## Opcodes

| Opcode        | Instruction               | CPUID | Description                                                                                                         |
| ------------- | ------------------------- | ----- | ------------------------------------------------------------------------------------------------------------------- |
| `F3 0F 5A /r` | `CVTSS2SD xmm1, xmm2/m32` | SSE2  | Convert one single precision floating-point value in xmm2/m32 to one double precision floating-point value in xmm1. |

For `cvtss2sd xmm1, xmm2`, each value drawn across the bytes it occupies, byte 0 on the right:

```
xmm1                      7.25                       1
xmm2             8           7           6      -0.375
      ------------------------------------------------
xmm1                      7.25                  -0.375
```

Only float 0 of xmm2 is read. It widens into the low double, and the high double of xmm1 is
unchanged.

## Related

- [`vcvtss2sd`](vcvtss2sd.md) -- the VEX and EVEX forms.
- [`cvtsd2ss`](cvtsd2ss.md) -- converts back.
- [`cvtps2pd`](cvtps2pd.md) -- converts packed values.
