# `minps` -- **Min**imum of **P**acked **S**ingle Precision Floating-Point Values

[MINPS -- Minimum of Packed Single Precision Floating-Point Values](sdm/minps.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                          |
| ------------- | ----------------------- | ----- | ------------------------------------------------------------------------------------ |
| `NP 0F 5D /r` | `MINPS xmm1, xmm2/m128` | SSE   | Return the minimum single precision floating-point values between xmm1 and xmm2/mem. |

For `minps xmm1, xmm2`, lane 0 on the right:

```
lane             3     2     1     0
xmm1             2     0     1   NaN
xmm2             3    -0   NaN    -5
            ------------------------
xmm1             2    -0   NaN    -5
```

Lane 3 returns the smaller value. Lanes 0 and 1 each contain a NaN and lane 2 compares two zeros:
all three return the `xmm2` value.

## Related

- [`vminps`](vminps.md) -- the VEX and EVEX forms.
- [`minss`](minss.md) -- the minimum of only the low single precision values.
- [`minpd`](minpd.md) -- the minimum of packed double precision values.
- [`maxps`](maxps.md) -- the maximum.
