# `mulps` -- **Mul**tiply **P**acked **S**ingle Precision Floating-Point Values

[MULPS -- Multiply Packed Single Precision Floating-Point Values](sdm/mulps.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                                             |
| ------------- | ----------------------- | ----- | ------------------------------------------------------------------------------------------------------- |
| `NP 0F 59 /r` | `MULPS xmm1, xmm2/m128` | SSE   | Multiply packed single precision floating-point values in xmm2/m128 with xmm1 and store result in xmm1. |

For `mulps xmm1, xmm2`, lane 0 on the right:

```
lane              3      2      1      0
xmm1            1.5     -2    0.5      3
xmm2              4    2.5   -0.5      3
            ----------------------------
xmm1              6     -5  -0.25      9
```

Each lane multiplies on its own, and the four products replace `xmm1`.

## Related

- [`vmulps`](vmulps.md) -- the VEX and EVEX forms.
- [`mulss`](mulss.md) -- multiplies only the low single precision value.
- [`mulpd`](mulpd.md) -- multiplies packed double precision values.
- [`divps`](divps.md) -- divides.
