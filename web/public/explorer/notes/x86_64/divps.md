# `divps` -- **Div**ide **P**acked **S**ingle Precision Floating-Point Values

[DIVPS -- Divide Packed Single Precision Floating-Point Values](sdm/divps.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                                                                |
| ------------- | ----------------------- | ----- | -------------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 5E /r` | `DIVPS xmm1, xmm2/m128` | SSE   | Divide packed single precision floating-point values in xmm1 by packed single precision floating-point values in xmm2/mem. |

For `divps xmm1, xmm2`, lane 0 on the right:

```
lane              3      2      1      0
xmm1              7     -9      1      6
xmm2              2      4      8   -0.5
            ----------------------------
xmm1            3.5  -2.25  0.125    -12
```

Each lane divides its `xmm1` value by its `xmm2` value, and the quotients replace `xmm1`.

## Related

- [`vdivps`](vdivps.md) -- the VEX and EVEX forms.
- [`divss`](divss.md) -- divides only the low single precision value.
- [`divpd`](divpd.md) -- divides packed double precision values.
- [`mulps`](mulps.md) -- multiplies.
