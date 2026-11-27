# `cvtps2pi` -- **C**on**v**er**t** **P**acked **S**ingle Precision Floating-Point Values to (**2**) **P**acked Dword **I**ntegers

[CVTPS2PI -- Convert Packed Single Precision Floating-Point Values to Packed Dword
Integers](sdm/cvtps2pi.md)

## Opcodes

| Opcode        | Instruction            | Description                                                                                                            |
| ------------- | ---------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 2D /r` | `CVTPS2PI mm, xmm/m64` | Convert two packed single precision floating-point values from xmm/m64 to two packed signed doubleword integers in mm. |

For `cvtps2pi mm, xmm` under MXCSR's reset value (1F80H), which rounds to nearest even, each value
drawn across the bytes it occupies, byte 0 on the right:

```
xmm            7.5          -2         2.5        -1.5
      ------------------------------------------------
mm                                       2          -2
```

Only the two low floats are read. Both sit halfway and go to the even neighbor.

## Related

- [`cvttps2pi`](cvttps2pi.md) -- the same conversion, truncating.
- [`cvtpi2ps`](cvtpi2ps.md) -- converts the other way.
- [`cvtpd2pi`](cvtpd2pi.md) -- converts from double precision values.
- [`cvtps2dq`](cvtps2dq.md) -- converts four values into an XMM register.
