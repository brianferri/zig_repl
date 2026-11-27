# `divsd` -- **Div**ide **S**calar **D**ouble Precision Floating-Point Value

[DIVSD -- Divide Scalar Double Precision Floating-Point Value](sdm/divsd.md)

## Opcodes

| Opcode        | Instruction            | CPUID | Description                                                                                                        |
| ------------- | ---------------------- | ----- | ------------------------------------------------------------------------------------------------------------------ |
| `F2 0F 5E /r` | `DIVSD xmm1, xmm2/m64` | SSE2  | Divide low double precision floating-point value in xmm1 by low double precision floating-point value in xmm2/m64. |

For `divsd xmm1, xmm2`, lane 0 on the right:

```
lane             1     0
xmm1            16    27
xmm2             3     6
            ------------
xmm1            16   4.5
```

Only lane 0 changes. Lane 1 of `xmm1` stays as it was, and lane 1 of `xmm2` doesn't affect the
result.

## Related

- [`vdivsd`](vdivsd.md) -- the VEX and EVEX forms.
- [`divpd`](divpd.md) -- divides every packed double precision value.
- [`divss`](divss.md) -- divides the low single precision value.
- [`mulsd`](mulsd.md) -- multiplies.
