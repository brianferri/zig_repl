# `cvtpd2pi` -- **C**on**v**er**t** **P**acked **D**ouble Precision Floating-Point Values to (**2**) **P**acked Dword **I**ntegers

[CVTPD2PI -- Convert Packed Double Precision Floating-Point Values to Packed Dword
Integers](sdm/cvtpd2pi.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                                                             |
| ------------- | ----------------------- | ----- | ----------------------------------------------------------------------------------------------------------------------- |
| `66 0F 2D /r` | `CVTPD2PI mm, xmm/m128` | SSE2  | Convert two packed double precision floating-point values from xmm/m128 to two packed signed doubleword integers in mm. |

An inexact result is rounded by the rounding control bits in MXCSR.

For `cvtpd2pi mm, xmm` under MXCSR's reset value (1F80H), which rounds to nearest even, each value
drawn across the bytes it occupies, byte 0 on the right:

```
xmm                        2.5                    -1.5
      ------------------------------------------------
mm                                       2          -2
```

The two doubles become the two doublewords of mm. Both values sit halfway and go to the even
neighbor.

## Related

- [`cvttpd2pi`](cvttpd2pi.md) -- truncates.
- [`cvtpi2pd`](cvtpi2pd.md) -- converts back.
- [`cvtpd2dq`](cvtpd2dq.md) -- writes the doublewords to an XMM register.
- [`cvtps2pi`](cvtps2pi.md) -- converts single precision values.
