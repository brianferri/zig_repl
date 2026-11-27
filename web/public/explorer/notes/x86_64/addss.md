# `addss` -- **Add** **S**calar **S**ingle Precision Floating-Point Values

[ADDSS -- Add Scalar Single Precision Floating-Point Values](sdm/addss.md)

## Opcodes

| Opcode        | Instruction            | CPUID | Description                                                                                           |
| ------------- | ---------------------- | ----- | ----------------------------------------------------------------------------------------------------- |
| `F3 0F 58 /r` | `ADDSS xmm1, xmm2/m32` | SSE   | Add the low single precision floating-point value from xmm2/mem to xmm1 and store the result in xmm1. |

For `addss xmm1, xmm2`, lane 0 on the right:

```
lane             3     2     1     0
xmm1             7     6     5   1.5
xmm2            -1    -1    -1  2.25
            ------------------------
xmm1             7     6     5  3.75
```

Only lane 0 changes. Lanes 1 to 3 of `xmm1` stay as they were, and lanes 1 to 3 of `xmm2` don't
affect the result.

## Related

- [`vaddss`](vaddss.md) -- the VEX and EVEX forms.
- [`addps`](addps.md) -- adds all four packed single precision values.
- [`addsd`](addsd.md) -- adds the low double precision value.
- [`subss`](subss.md) -- subtracts.
