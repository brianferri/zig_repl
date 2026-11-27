# `addpd` -- **Add** **P**acked **D**ouble Precision Floating-Point Values

[ADDPD -- Add Packed Double Precision Floating-Point Values](sdm/addpd.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                                       |
| ------------- | ----------------------- | ----- | ------------------------------------------------------------------------------------------------- |
| `66 0F 58 /r` | `ADDPD xmm1, xmm2/m128` | SSE2  | Add packed double precision floating-point values from xmm2/mem to xmm1 and store result in xmm1. |

For `addpd xmm1, xmm2`, lane 0 on the right:

```
lane              1      0
xmm1          100.5  -0.75
xmm2           -0.5   2.25
            --------------
xmm1            100    1.5
```

Each quadword lane adds on its own, and the two sums replace `xmm1`.

## Related

- [`vaddpd`](vaddpd.md) -- the VEX and EVEX forms.
- [`addsd`](addsd.md) -- adds only the low double precision value.
- [`addps`](addps.md) -- adds packed single precision values.
- [`subpd`](subpd.md) -- subtracts.
