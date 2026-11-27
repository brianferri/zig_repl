# `sqrtpd` -- **Sq**uare **R**oo**t** of **P**acked **D**ouble Precision Floating-Point Values

[SQRTPD -- Square Root of Double Precision Floating-Point Values](sdm/sqrtpd.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                                                            |
| ------------- | ------------------------ | ----- | ---------------------------------------------------------------------------------------------------------------------- |
| `66 0F 51 /r` | `SQRTPD xmm1, xmm2/m128` | SSE2  | Computes Square Roots of the packed double precision floating-point values in xmm2/m128 and stores the result in xmm1. |

The `p` comes from the SDM's row, "Computes Square Roots of the packed double precision
floating-point values".

For `sqrtpd xmm1, xmm2`, lane 0 on the right:

```
lane               1       0
xmm2           10000  0.0625
            ----------------
xmm1             100    0.25
```

Each quadword lane takes the square root of its `xmm2` value. The old contents of `xmm1` don't
affect the result.

## Related

- [`vsqrtpd`](vsqrtpd.md) -- the VEX and EVEX forms.
- [`sqrtsd`](sqrtsd.md) -- the square root of only the low double precision value.
- [`sqrtps`](sqrtps.md) -- square roots of packed single precision values.
