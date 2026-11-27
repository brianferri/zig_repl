# `cvttps2dq` -- **C**on**v**er**t** With **T**runcation **P**acked **S**ingle Precision Floating-Point Values to (**2**) Packed Signed **D**oubleword Integer Values

[CVTTPS2DQ -- Convert With Truncation Packed Single Precision Floating-Point Values to
Packed Signed Doubleword Integer Values](sdm/cvttps2dq.md)

## Opcodes

| Opcode        | Instruction                 | CPUID | Description                                                                                                                                |
| ------------- | --------------------------- | ----- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| `F3 0F 5B /r` | `CVTTPS2DQ xmm1, xmm2/m128` | SSE2  | Convert four packed single precision floating-point values from xmm2/mem to four packed signed doubleword values in xmm1 using truncation. |

The SDM doesn't spell out the `q` in `cvttps2dq`.

An inexact result is truncated (rounded toward zero).

For `cvttps2dq xmm1, xmm2`, dword 0 on the right:

```
lane              3            2            1            0
xmm2     3000000000         -1.5          2.5         1.75
      ----------------------------------------------------
xmm1    -2147483648           -1            2            1
```

Each lane rounds toward zero: 2.5 becomes 2, -1.5 becomes -1 and 1.75 becomes 1. 3000000000 is past
the largest doubleword, so lane 3 gets the integer indefinite value 80000000H, -2147483648, when the
invalid exception is masked.

## Related

- [`vcvttps2dq`](vcvttps2dq.md) -- the VEX and EVEX forms.
- [`cvtps2dq`](cvtps2dq.md) -- rounds by MXCSR.
- [`cvtdq2ps`](cvtdq2ps.md) -- converts back.
- [`cvttps2pi`](cvttps2pi.md) -- writes the doublewords to an MMX register.
- [`cvttpd2dq`](cvttpd2dq.md) -- converts double precision values.
