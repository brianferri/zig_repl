# `mulpd` -- **Mul**tiply **P**acked **D**ouble Precision Floating-Point Values

[MULPD -- Multiply Packed Double Precision Floating-Point Values](sdm/mulpd.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                                             |
| ------------- | ----------------------- | ----- | ------------------------------------------------------------------------------------------------------- |
| `66 0F 59 /r` | `MULPD xmm1, xmm2/m128` | SSE2  | Multiply packed double precision floating-point values in xmm2/m128 with xmm1 and store result in xmm1. |

For `mulpd xmm1, xmm2`, lane 0 on the right:

```
lane              1      0
xmm1          -1.25   1024
xmm2              8  0.375
            --------------
xmm1            -10    384
```

Each quadword lane multiplies on its own, and the two products replace `xmm1`.

## Related

- [`vmulpd`](vmulpd.md) -- the VEX and EVEX forms.
- [`mulsd`](mulsd.md) -- multiplies only the low double precision value.
- [`mulps`](mulps.md) -- multiplies packed single precision values.
- [`divpd`](divpd.md) -- divides.
