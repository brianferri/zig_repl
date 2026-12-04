# `cvtsd2ss` -- **C**on**v**er**t** **S**calar **D**ouble Precision Floating-Point Value to (**2**) **S**calar **S**ingle Precision Floating-Point Value

[CVTSD2SS -- Convert Scalar Double Precision Floating-Point Value to Scalar Single
Precision Floating-Point Value](sdm/cvtsd2ss.md)

## Opcodes

| Opcode        | Instruction               | CPUID | Description                                                                                                         |
| ------------- | ------------------------- | ----- | ------------------------------------------------------------------------------------------------------------------- |
| `F2 0F 5A /r` | `CVTSD2SS xmm1, xmm2/m64` | SSE2  | Convert one double precision floating-point value in xmm2/m64 to one single precision floating-point value in xmm1. |

An inexact result is rounded by the rounding control bits in MXCSR.

For `cvtsd2ss xmm1, xmm2` under MXCSR's reset value (1F80H), which rounds to nearest even, each
value drawn across the bytes it occupies, byte 0 on the right:

```
xmm1             4           3           2           1
xmm2                       9.5                16777217
      ------------------------------------------------
xmm1             4           3           2    16777216
```

Only the low double of xmm2 is read. It narrows into float 0, rounding to the even neighbor since
16777217 needs 25 significant bits, and floats 1 to 3 of xmm1 are unchanged.

## Related

- [`vcvtsd2ss`](vcvtsd2ss.md) -- the VEX and EVEX forms.
- [`cvtss2sd`](cvtss2sd.md) -- converts back.
- [`cvtpd2ps`](cvtpd2ps.md) -- converts every packed value.
