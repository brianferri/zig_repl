# `minsd` -- Return **Min**imum **S**calar **D**ouble Precision Floating-Point Value

[MINSD -- Return Minimum Scalar Double Precision Floating-Point Value](sdm/minsd.md)

## Opcodes

| Opcode        | Instruction            | CPUID | Description                                                                                |
| ------------- | ---------------------- | ----- | ------------------------------------------------------------------------------------------ |
| `F2 0F 5D /r` | `MINSD xmm1, xmm2/m64` | SSE2  | Return the minimum scalar double precision floating-point value between xmm2/m64 and xmm1. |

The SDM's Description goes on: when both values are 0.0 of either sign, or when only one value is
a NaN, the value in the second source operand is the result.

For `minsd xmm1, xmm2`, lane 0 on the right:

```
lane             1     0
xmm1             8   1.5
xmm2          0.25   NaN
            ------------
xmm1             8   NaN
```

Lane 0 of `xmm2` is a NaN, and the result is that `xmm2` value. Lane 1 of `xmm1` stays as it was.

## Related

- [`vminsd`](vminsd.md) -- the VEX and EVEX forms.
- [`minpd`](minpd.md) -- the minimum of every packed double precision value.
- [`minss`](minss.md) -- the minimum of the low single precision values.
- [`maxsd`](maxsd.md) -- the maximum.
