# `divss` -- **Div**ide **S**calar **S**ingle Precision Floating-Point Values

[DIVSS -- Divide Scalar Single Precision Floating-Point Values](sdm/divss.md)

## Opcodes

| Opcode        | Instruction            | CPUID | Description                                                                                                        |
| ------------- | ---------------------- | ----- | ------------------------------------------------------------------------------------------------------------------ |
| `F3 0F 5E /r` | `DIVSS xmm1, xmm2/m32` | SSE   | Divide low single precision floating-point value in xmm1 by low single precision floating-point value in xmm2/m32. |

For `divss xmm1, xmm2`, lane 0 on the right:

```
lane               3       2       1       0
xmm1               4       3       2       1
xmm2               5       5       5      -8
            --------------------------------
xmm1               4       3       2  -0.125
```

Only lane 0 changes. Lanes 1 to 3 of `xmm1` stay as they were, and lanes 1 to 3 of `xmm2` don't
affect the result.

## Related

- [`vdivss`](vdivss.md) -- the VEX and EVEX forms.
- [`divps`](divps.md) -- divides all four packed single precision values.
- [`divsd`](divsd.md) -- divides the low double precision value.
- [`mulss`](mulss.md) -- multiplies.
