# `maxsd` -- Return **Max**imum **S**calar **D**ouble Precision Floating-Point Value

[MAXSD -- Return Maximum Scalar Double Precision Floating-Point Value](sdm/maxsd.md)

## Opcodes

| Opcode        | Instruction            | CPUID | Description                                                                                |
| ------------- | ---------------------- | ----- | ------------------------------------------------------------------------------------------ |
| `F2 0F 5F /r` | `MAXSD xmm1, xmm2/m64` | SSE2  | Return the maximum scalar double precision floating-point value between xmm2/m64 and xmm1. |

The SDM's Description goes on: when both values are 0.0 of either sign, or when only one value is
a NaN, the value in the second source operand is the result.

For `maxsd xmm1, xmm2`, lane 0 on the right:

```
lane             1     0
xmm1            -1     0
xmm2             5    -0
            ------------
xmm1            -1    -0
```

Lane 0 compares two zeros and returns the `xmm2` one, -0. Lane 1 of `xmm1` stays as it was.

## Related

- [`vmaxsd`](vmaxsd.md) -- the VEX and EVEX forms.
- [`maxpd`](maxpd.md) -- the maximum of every packed double precision value.
- [`maxss`](maxss.md) -- the maximum of the low single precision values.
- [`minsd`](minsd.md) -- the minimum.
