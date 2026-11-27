# `sqrtps` -- **Sq**uare **R**oo**t**s of **P**acked **S**ingle Precision Floating-Point Values

[SQRTPS -- Square Root of Single Precision Floating-Point Values](sdm/sqrtps.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                                                            |
| ------------- | ------------------------ | ----- | ---------------------------------------------------------------------------------------------------------------------- |
| `NP 0F 51 /r` | `SQRTPS xmm1, xmm2/m128` | SSE   | Computes Square Roots of the packed single precision floating-point values in xmm2/m128 and stores the result in xmm1. |

The name takes "packed" from the SDM's row, "Computes Square Roots of the packed single precision
floating-point values"; the entry title leaves it out.

For `sqrtps xmm1, xmm2`, lane 0 on the right:

```
lane             3     2     1     0
xmm2          2.25    16  0.25  6.25
            ------------------------
xmm1           1.5     4   0.5   2.5
```

Each lane takes the square root of its `xmm2` value. The old contents of `xmm1` don't affect the
result.

## Related

- [`vsqrtps`](vsqrtps.md) -- the VEX and EVEX forms.
- [`sqrtss`](sqrtss.md) -- the square root of only the low single precision value.
- [`sqrtpd`](sqrtpd.md) -- square roots of packed double precision values.
