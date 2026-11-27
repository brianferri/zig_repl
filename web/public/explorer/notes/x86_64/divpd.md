# `divpd` -- **Div**ide **P**acked **D**ouble Precision Floating-Point Values

[DIVPD -- Divide Packed Double Precision Floating-Point Values](sdm/divpd.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                                                                |
| ------------- | ----------------------- | ----- | -------------------------------------------------------------------------------------------------------------------------- |
| `66 0F 5E /r` | `DIVPD xmm1, xmm2/m128` | SSE2  | Divide packed double precision floating-point values in xmm1 by packed double precision floating-point values in xmm2/mem. |

For `divpd xmm1, xmm2`, lane 0 on the right:

```
lane             1     0
xmm1            -3    10
xmm2          0.25     4
            ------------
xmm1           -12   2.5
```

Each quadword lane divides its `xmm1` value by its `xmm2` value, and the quotients replace `xmm1`.

## Related

- [`vdivpd`](vdivpd.md) -- the VEX and EVEX forms.
- [`divsd`](divsd.md) -- divides only the low double precision value.
- [`divps`](divps.md) -- divides packed single precision values.
- [`mulpd`](mulpd.md) -- multiplies.
