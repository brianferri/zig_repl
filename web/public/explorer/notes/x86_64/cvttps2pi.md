# `cvttps2pi` -- **C**on**v**er**t** With **T**runcation **P**acked **S**ingle Precision Floating-Point Values to (**2**) **P**acked Dword **I**ntegers

[CVTTPS2PI -- Convert With Truncation Packed Single Precision Floating-Point Values to Packed
Dword Integers](sdm/cvttps2pi.md)

## Opcodes

| Opcode        | Instruction             | Description                                                                                                                      |
| ------------- | ----------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 2C /r` | `CVTTPS2PI mm, xmm/m64` | Convert two single precision floating-point values from xmm/m64 to two signed doubleword signed integers in mm using truncation. |

For `cvttps2pi mm, xmm`, each value drawn across the bytes it occupies, byte 0 on the right:

```
xmm            7.5          -2         2.5        -1.5
      ------------------------------------------------
mm                                       2          -1
```

Only the two low floats are read, and each rounds toward zero.

## Related

- [`cvtps2pi`](cvtps2pi.md) -- the same conversion, rounding by MXCSR.
- [`cvtpi2ps`](cvtpi2ps.md) -- converts the other way.
- [`cvttpd2pi`](cvttpd2pi.md) -- converts from double precision values.
- [`cvttps2dq`](cvttps2dq.md) -- converts four values into an XMM register.
