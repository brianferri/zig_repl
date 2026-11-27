# `addsd` -- **Add** **S**calar **D**ouble Precision Floating-Point Values

[ADDSD -- Add Scalar Double Precision Floating-Point Values](sdm/addsd.md)

## Opcodes

| Opcode        | Instruction            | CPUID | Description                                                                                           |
| ------------- | ---------------------- | ----- | ----------------------------------------------------------------------------------------------------- |
| `F2 0F 58 /r` | `ADDSD xmm1, xmm2/m64` | SSE2  | Add the low double precision floating-point value from xmm2/mem to xmm1 and store the result in xmm1. |

For `addsd xmm1, xmm2`, lane 0 on the right:

```
lane             1     0
xmm1             9  -0.5
xmm2             4  0.75
            ------------
xmm1             9  0.25
```

Only lane 0 changes. Lane 1 of `xmm1` stays as it was, and lane 1 of `xmm2` doesn't affect the
result.

## Related

- [`vaddsd`](vaddsd.md) -- the VEX and EVEX forms.
- [`addpd`](addpd.md) -- adds every packed double precision value.
- [`addss`](addss.md) -- adds the low single precision value.
- [`subsd`](subsd.md) -- subtracts.
