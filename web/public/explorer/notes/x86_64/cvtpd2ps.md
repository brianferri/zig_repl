# `cvtpd2ps` -- **C**on**v**er**t** **P**acked **D**ouble Precision Floating-Point Values to (**2**) **P**acked **S**ingle Precision Floating-Point Values

[CVTPD2PS -- Convert Packed Double Precision Floating-Point Values to Packed Single
Precision Floating-Point Values](sdm/cvtpd2ps.md)

## Opcodes

| Opcode        | Instruction                | CPUID | Description                                                                                                                  |
| ------------- | -------------------------- | ----- | ---------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 5A /r` | `CVTPD2PS xmm1, xmm2/m128` | SSE2  | Convert two packed double precision floating-point values in xmm2/mem to two single precision floating-point values in xmm1. |

An inexact result is rounded by the rounding control bits in MXCSR.

For `cvtpd2ps xmm1, xmm2` under MXCSR's reset value (1F80H), which rounds to nearest even, each
value drawn across the bytes it occupies, byte 0 on the right:

```
xmm2                       3.5                16777217
      ------------------------------------------------
xmm1             0           0         3.5    16777216
```

The two doubles narrow into the two low floats and bits 127:64 are zeroed. 16777217 needs 25
significant bits, one more than a float holds, so it rounds to the even neighbor.

## Related

- [`vcvtpd2ps`](vcvtpd2ps.md) -- the VEX and EVEX forms.
- [`cvtps2pd`](cvtps2pd.md) -- converts back.
- [`cvtsd2ss`](cvtsd2ss.md) -- converts only the low value.
