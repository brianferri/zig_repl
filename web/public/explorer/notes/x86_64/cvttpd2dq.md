# `cvttpd2dq` -- **C**on**v**er**t** with **T**runcation **P**acked **D**ouble Precision Floating-Point Values to (**2**) Packed **D**oubleword Integers

[CVTTPD2DQ -- Convert with Truncation Packed Double Precision Floating-Point Values to
Packed Doubleword Integers](sdm/cvttpd2dq.md)

## Opcodes

| Opcode        | Instruction                 | CPUID | Description                                                                                                                       |
| ------------- | --------------------------- | ----- | --------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F E6 /r` | `CVTTPD2DQ xmm1, xmm2/m128` | SSE2  | Convert two packed double precision floating-point values in xmm2/mem to two signed doubleword integers in xmm1 using truncation. |

The SDM doesn't spell out the `q` in `cvttpd2dq`.

An inexact result is truncated (rounded toward zero).

For `cvttpd2dq xmm1, xmm2`, each value drawn across the bytes it occupies, byte 0 on the right:

```
xmm2                       2.5                    -1.5
      ------------------------------------------------
xmm1             0           0           2          -1
```

The two doubles become the two low doublewords, each rounded toward zero, and bits 127:64 are
zeroed.

## Related

- [`vcvttpd2dq`](vcvttpd2dq.md) -- the VEX and EVEX forms.
- [`cvtpd2dq`](cvtpd2dq.md) -- rounds by MXCSR.
- [`cvtdq2pd`](cvtdq2pd.md) -- converts back.
- [`cvttpd2pi`](cvttpd2pi.md) -- writes the doublewords to an MMX register.
- [`cvttps2dq`](cvttps2dq.md) -- converts single precision values.
