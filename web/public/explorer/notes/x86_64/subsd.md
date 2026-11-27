# `subsd` -- **Sub**tract **S**calar **D**ouble Precision Floating-Point Value

[SUBSD -- Subtract Scalar Double Precision Floating-Point Value](sdm/subsd.md)

## Opcodes

| Opcode        | Instruction            | CPUID | Description                                                                                                |
| ------------- | ---------------------- | ----- | ---------------------------------------------------------------------------------------------------------- |
| `F2 0F 5C /r` | `SUBSD xmm1, xmm2/m64` | SSE2  | Subtract the low double precision floating-point value in xmm2/m64 from xmm1 and store the result in xmm1. |

For `subsd xmm1, xmm2`, lane 0 on the right:

```
lane             1     0
xmm1            -4  12.5
xmm2             6   0.5
            ------------
xmm1            -4    12
```

Only lane 0 changes. Lane 1 of `xmm1` stays as it was, and lane 1 of `xmm2` doesn't affect the
result.

## Related

- [`vsubsd`](vsubsd.md) -- the VEX and EVEX forms.
- [`subpd`](subpd.md) -- subtracts every packed double precision value.
- [`subss`](subss.md) -- subtracts the low single precision value.
- [`addsd`](addsd.md) -- adds.
