# `mulss` -- **Mul**tiply **S**calar **S**ingle Precision Floating-Point Values

[MULSS -- Multiply Scalar Single Precision Floating-Point Values](sdm/mulss.md)

## Opcodes

| Opcode        | Instruction           | CPUID | Description                                                                                                                  |
| ------------- | --------------------- | ----- | ---------------------------------------------------------------------------------------------------------------------------- |
| `F3 0F 59 /r` | `MULSS xmm1,xmm2/m32` | SSE   | Multiply the low single precision floating-point value in xmm2/m32 by the low single precision floating-point value in xmm1. |

For `mulss xmm1, xmm2`, lane 0 on the right:

```
lane             3     2     1     0
xmm1           0.5   0.5   0.5    -3
xmm2             9     9     9   1.5
            ------------------------
xmm1           0.5   0.5   0.5  -4.5
```

Only lane 0 changes. Lanes 1 to 3 of `xmm1` stay as they were, and lanes 1 to 3 of `xmm2` don't
affect the result.

## Related

- [`vmulss`](vmulss.md) -- the VEX and EVEX forms.
- [`mulps`](mulps.md) -- multiplies all four packed single precision values.
- [`mulsd`](mulsd.md) -- multiplies the low double precision value.
- [`divss`](divss.md) -- divides.
