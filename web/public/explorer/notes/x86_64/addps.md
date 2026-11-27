# `addps` -- **Add** **P**acked **S**ingle Precision Floating-Point Values

[ADDPS -- Add Packed Single Precision Floating-Point Values](sdm/addps.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                                        |
| ------------- | ----------------------- | ----- | -------------------------------------------------------------------------------------------------- |
| `NP 0F 58 /r` | `ADDPS xmm1, xmm2/m128` | SSE   | Add packed single precision floating-point values from xmm2/m128 to xmm1 and store result in xmm1. |

For `addps xmm1, xmm2`, lane 0 on the right:

```
lane             3     2     1     0
xmm1           1.5    -2  0.25     8
xmm2           2.5   0.5  0.25    -3
            ------------------------
xmm1             4  -1.5   0.5     5
```

Each lane adds on its own, and the four sums replace `xmm1`.

## Related

- [`vaddps`](vaddps.md) -- the VEX and EVEX forms.
- [`addss`](addss.md) -- adds only the low single precision value.
- [`addpd`](addpd.md) -- adds packed double precision values.
- [`subps`](subps.md) -- subtracts.
