# `mulsd` -- **Mul**tiply **S**calar **D**ouble Precision Floating-Point Value

[MULSD -- Multiply Scalar Double Precision Floating-Point Value](sdm/mulsd.md)

## Opcodes

| Opcode        | Instruction           | CPUID | Description                                                                                                              |
| ------------- | --------------------- | ----- | ------------------------------------------------------------------------------------------------------------------------ |
| `F2 0F 59 /r` | `MULSD xmm1,xmm2/m64` | SSE2  | Multiply the low double precision floating-point value in xmm2/m64 by low double precision floating-point value in xmm1. |

For `mulsd xmm1, xmm2`, lane 0 on the right:

```
lane              1      0
xmm1              1  0.125
xmm2              2     40
            --------------
xmm1              1      5
```

Only lane 0 changes. Lane 1 of `xmm1` stays as it was, and lane 1 of `xmm2` doesn't affect the
result.

## Related

- [`vmulsd`](vmulsd.md) -- the VEX and EVEX forms.
- [`mulpd`](mulpd.md) -- multiplies every packed double precision value.
- [`mulss`](mulss.md) -- multiplies the low single precision value.
- [`divsd`](divsd.md) -- divides.
