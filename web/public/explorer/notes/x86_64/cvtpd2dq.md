# `cvtpd2dq` -- **C**on**v**er**t** **P**acked **D**ouble Precision Floating-Point Values to (**2**) Packed **D**oubleword Integers

[CVTPD2DQ -- Convert Packed Double Precision Floating-Point Values to Packed Doubleword
Integers](sdm/cvtpd2dq.md)

## Opcodes

| Opcode        | Instruction                | CPUID | Description                                                                                                      |
| ------------- | -------------------------- | ----- | ---------------------------------------------------------------------------------------------------------------- |
| `F2 0F E6 /r` | `CVTPD2DQ xmm1, xmm2/m128` | SSE2  | Convert two packed double precision floating-point values in xmm2/mem to two signed doubleword integers in xmm1. |

The SDM doesn't spell out the `q` in `cvtpd2dq`.

An inexact result is rounded by the rounding control bits in MXCSR.

For `cvtpd2dq xmm1, xmm2` under MXCSR's reset value (1F80H), which rounds to nearest even, each
value drawn across the bytes it occupies, byte 0 on the right:

```
xmm2                       2.5                    -1.5
      ------------------------------------------------
xmm1             0           0           2          -2
```

The two doubles become the two low doublewords and bits 127:64 are zeroed. Both values sit halfway
and go to the even neighbor.

## Related

- [`vcvtpd2dq`](vcvtpd2dq.md) -- the VEX and EVEX forms.
- [`cvttpd2dq`](cvttpd2dq.md) -- truncates.
- [`cvtdq2pd`](cvtdq2pd.md) -- converts back.
- [`cvtpd2pi`](cvtpd2pi.md) -- writes the doublewords to an MMX register.
- [`cvtps2dq`](cvtps2dq.md) -- converts single precision values.
