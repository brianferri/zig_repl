# `cvtps2dq` -- **C**on**v**er**t** **P**acked **S**ingle Precision Floating-Point Values to (**2**) Packed Signed **D**oubleword Integer Values

[CVTPS2DQ -- Convert Packed Single Precision Floating-Point Values to Packed Signed
Doubleword Integer Values](sdm/cvtps2dq.md)

## Opcodes

| Opcode        | Instruction                | CPUID | Description                                                                                                               |
| ------------- | -------------------------- | ----- | ------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 5B /r` | `CVTPS2DQ xmm1, xmm2/m128` | SSE2  | Convert four packed single precision floating-point values from xmm2/mem to four packed signed doubleword values in xmm1. |

The SDM doesn't spell out the `q` in `cvtps2dq`.

An inexact result is rounded by the rounding control bits in MXCSR.

For `cvtps2dq xmm1, xmm2` under MXCSR's reset value (1F80H), which rounds to nearest even, dword 0
on the right:

```
lane              3            2            1            0
xmm2     3000000000         -1.5          2.5         1.75
      ----------------------------------------------------
xmm1    -2147483648           -2            2            2
```

2.5 and -1.5 sit halfway and go to the even neighbor. 3000000000 is past the largest doubleword, so
lane 3 gets the integer indefinite value 80000000H, -2147483648, when the invalid exception is
masked.

## Related

- [`vcvtps2dq`](vcvtps2dq.md) -- the VEX and EVEX forms.
- [`cvttps2dq`](cvttps2dq.md) -- truncates.
- [`cvtdq2ps`](cvtdq2ps.md) -- converts back.
- [`cvtps2pi`](cvtps2pi.md) -- writes the doublewords to an MMX register.
- [`cvtpd2dq`](cvtpd2dq.md) -- converts double precision values.
