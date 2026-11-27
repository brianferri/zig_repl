# `subps` -- **Sub**tract **P**acked **S**ingle Precision Floating-Point Values

[SUBPS -- Subtract Packed Single Precision Floating-Point Values](sdm/subps.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                                            |
| ------------- | ----------------------- | ----- | ------------------------------------------------------------------------------------------------------ |
| `NP 0F 5C /r` | `SUBPS xmm1, xmm2/m128` | SSE   | Subtract packed single precision floating-point values in xmm2/mem from xmm1 and store result in xmm1. |

For `subps xmm1, xmm2`, lane 0 on the right:

```
lane             3     2     1     0
xmm1            10   1.5    -4  0.75
xmm2           2.5     3     4  0.25
            ------------------------
xmm1           7.5  -1.5    -8   0.5
```

Each lane subtracts its `xmm2` value from its `xmm1` value, and the differences replace `xmm1`.

## Related

- [`vsubps`](vsubps.md) -- the VEX and EVEX forms.
- [`subss`](subss.md) -- subtracts only the low single precision value.
- [`subpd`](subpd.md) -- subtracts packed double precision values.
- [`addps`](addps.md) -- adds.
