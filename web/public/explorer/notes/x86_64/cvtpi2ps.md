# `cvtpi2ps` -- **C**on**v**er**t** **P**acked Dword **I**ntegers to (**2**) **P**acked **S**ingle Precision Floating-Point Values

[CVTPI2PS -- Convert Packed Dword Integers to Packed Single Precision Floating-Point
Values](sdm/cvtpi2ps.md)

## Opcodes

| Opcode        | Instruction            | Description                                                                                              |
| ------------- | ---------------------- | -------------------------------------------------------------------------------------------------------- |
| `NP 0F 2A /r` | `CVTPI2PS xmm, mm/m64` | Convert two signed doubleword integers from mm/m64 to two single precision floating-point values in xmm. |

For `cvtpi2ps xmm, mm`, each value drawn across the bytes it occupies, byte 0 on the right:

```
xmm            4.5          -3        0.25           1
mm                                       7          -6
      ------------------------------------------------
xmm            4.5          -3           7          -6
```

The two doublewords of mm convert into the two low floats, and the high quadword of xmm keeps what
it held.

## Related

- [`cvtps2pi`](cvtps2pi.md) -- converts the other way, rounding.
- [`cvttps2pi`](cvttps2pi.md) -- converts the other way, truncating.
- [`cvtpi2pd`](cvtpi2pd.md) -- converts to double precision values.
- [`cvtdq2ps`](cvtdq2ps.md) -- converts four doublewords from an XMM register.
