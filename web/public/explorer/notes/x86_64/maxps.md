# `maxps` -- **Max**imum of **P**acked **S**ingle Precision Floating-Point Values

[MAXPS -- Maximum of Packed Single Precision Floating-Point Values](sdm/maxps.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                          |
| ------------- | ----------------------- | ----- | ------------------------------------------------------------------------------------ |
| `NP 0F 5F /r` | `MAXPS xmm1, xmm2/m128` | SSE   | Return the maximum single precision floating-point values between xmm1 and xmm2/mem. |

For `maxps xmm1, xmm2`, lane 0 on the right:

```
lane             3     2     1     0
xmm1           NaN   1.5     0    -2
xmm2             4   NaN    -0    -3
            ------------------------
xmm1             4   NaN    -0    -2
```

Lane 0 returns the larger value. Lane 1 compares two zeros, and lanes 2 and 3 each contain a NaN:
all three return the `xmm2` value.

## Related

- [`vmaxps`](vmaxps.md) -- the VEX and EVEX forms.
- [`maxss`](maxss.md) -- the maximum of only the low single precision values.
- [`maxpd`](maxpd.md) -- the maximum of packed double precision values.
- [`minps`](minps.md) -- the minimum.
