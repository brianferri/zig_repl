# `subpd` -- **Sub**tract **P**acked **D**ouble Precision Floating-Point Values

[SUBPD -- Subtract Packed Double Precision Floating-Point Values](sdm/subpd.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                                            |
| ------------- | ----------------------- | ----- | ------------------------------------------------------------------------------------------------------ |
| `66 0F 5C /r` | `SUBPD xmm1, xmm2/m128` | SSE2  | Subtract packed double precision floating-point values in xmm2/mem from xmm1 and store result in xmm1. |

For `subpd xmm1, xmm2`, lane 0 on the right:

```
lane              1      0
xmm1              1   -6.5
xmm2          0.125    0.5
            --------------
xmm1          0.875     -7
```

Each quadword lane subtracts its `xmm2` value from its `xmm1` value, and the differences replace
`xmm1`.

## Related

- [`vsubpd`](vsubpd.md) -- the VEX and EVEX forms.
- [`subsd`](subsd.md) -- subtracts only the low double precision value.
- [`subps`](subps.md) -- subtracts packed single precision values.
- [`addpd`](addpd.md) -- adds.
