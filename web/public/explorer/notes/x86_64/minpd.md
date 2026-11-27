# `minpd` -- **Min**imum of **P**acked **D**ouble Precision Floating-Point Values

[MINPD -- Minimum of Packed Double Precision Floating-Point Values](sdm/minpd.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                         |
| ------------- | ----------------------- | ----- | ----------------------------------------------------------------------------------- |
| `66 0F 5D /r` | `MINPD xmm1, xmm2/m128` | SSE2  | Return the minimum double precision floating-point values between xmm1 and xmm2/mem |

The SDM's Description goes on: when both values are 0.0 of either sign, or when only one value is
a NaN, the value in the second operand is the result.

For `minpd xmm1, xmm2`, lane 0 on the right:

```
lane             1     0
xmm1           0.5     0
xmm2          -1.5    -0
            ------------
xmm1          -1.5    -0
```

Lane 1 returns the smaller value; lane 0 compares two zeros and returns the `xmm2` one, -0.

## Related

- [`vminpd`](vminpd.md) -- the VEX and EVEX forms.
- [`minsd`](minsd.md) -- the minimum of the low double precision values.
- [`minps`](minps.md) -- the minimum of packed single precision values.
- [`maxpd`](maxpd.md) -- the maximum.
