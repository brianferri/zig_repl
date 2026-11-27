# `cvttpd2pi` -- **C**on**v**er**t** With **T**runcation **P**acked **D**ouble Precision Floating-Point Values to (**2**) **P**acked Dword **I**ntegers

[CVTTPD2PI -- Convert With Truncation Packed Double Precision Floating-Point Values to
Packed Dword Integers](sdm/cvttpd2pi.md)

## Opcodes

| Opcode        | Instruction              | Description                                                                                                                              |
| ------------- | ------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 2C /r` | `CVTTPD2PI mm, xmm/m128` | Convert two packer double precision floating-point values from xmm/m128 to two packed signed doubleword integers in mm using truncation. |

An inexact result is truncated (rounded toward zero).

For `cvttpd2pi mm, xmm`, each value drawn across the bytes it occupies, byte 0 on the right:

```
xmm                        2.5                    -1.5
      ------------------------------------------------
mm                                       2          -1
```

The two doubles become the two doublewords of mm, each rounded toward zero.

## Related

- [`cvtpd2pi`](cvtpd2pi.md) -- rounds by MXCSR.
- [`cvtpi2pd`](cvtpi2pd.md) -- converts back.
- [`cvttpd2dq`](cvttpd2dq.md) -- writes the doublewords to an XMM register.
- [`cvttps2pi`](cvttps2pi.md) -- converts single precision values.
