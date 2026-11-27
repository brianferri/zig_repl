# `maxpd` -- **Max**imum of **P**acked **D**ouble Precision Floating-Point Values

[MAXPD -- Maximum of Packed Double Precision Floating-Point Values](sdm/maxpd.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                           |
| ------------- | ----------------------- | ----- | ------------------------------------------------------------------------------------- |
| `66 0F 5F /r` | `MAXPD xmm1, xmm2/m128` | SSE2  | Return the maximum double precision floating-point values between xmm1 and xmm2/m128. |

The SDM's Description goes on: when both values are 0.0 of either sign, or when only one value is
a NaN, the value in the second operand is the result.

For `maxpd xmm1, xmm2`, lane 0 on the right:

```
lane             1     0
xmm1            -0   2.5
xmm2             0    -7
            ------------
xmm1             0   2.5
```

Lane 0 returns the larger value; lane 1 compares two zeros and returns the `xmm2` one.

## Related

- [`vmaxpd`](vmaxpd.md) -- the VEX and EVEX forms.
- [`maxsd`](maxsd.md) -- the maximum of the low double precision values.
- [`maxps`](maxps.md) -- the maximum of packed single precision values.
- [`minpd`](minpd.md) -- the minimum.
