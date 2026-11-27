# `maxss` -- Return **Max**imum **S**calar **S**ingle Precision Floating-Point Value

[MAXSS -- Return Maximum Scalar Single Precision Floating-Point Value](sdm/maxss.md)

## Opcodes

| Opcode        | Instruction            | CPUID | Description                                                                                |
| ------------- | ---------------------- | ----- | ------------------------------------------------------------------------------------------ |
| `F3 0F 5F /r` | `MAXSS xmm1, xmm2/m32` | SSE   | Return the maximum scalar single precision floating-point value between xmm2/m32 and xmm1. |

For `maxss xmm1, xmm2`, lane 0 on the right:

```
lane             3     2     1     0
xmm1             3     2     1   NaN
xmm2            -1    -1    -1   2.5
            ------------------------
xmm1             3     2     1   2.5
```

Lane 0 of `xmm1` is a NaN, so the result is the `xmm2` value. Lanes 1 to 3 of `xmm1` stay as they
were.

## Related

- [`vmaxss`](vmaxss.md) -- the VEX and EVEX forms.
- [`maxps`](maxps.md) -- the maximum of all four packed single precision values.
- [`maxsd`](maxsd.md) -- the maximum of the low double precision values.
- [`minss`](minss.md) -- the minimum.
