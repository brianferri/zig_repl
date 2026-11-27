# `subss` -- **Sub**tract **S**calar **S**ingle Precision Floating-Point Value

[SUBSS -- Subtract Scalar Single Precision Floating-Point Value](sdm/subss.md)

## Opcodes

| Opcode        | Instruction            | CPUID | Description                                                                                                |
| ------------- | ---------------------- | ----- | ---------------------------------------------------------------------------------------------------------- |
| `F3 0F 5C /r` | `SUBSS xmm1, xmm2/m32` | SSE   | Subtract the low single precision floating-point value in xmm2/m32 from xmm1 and store the result in xmm1. |

For `subss xmm1, xmm2`, lane 0 on the right:

```
lane             3     2     1     0
xmm1             3     2     1   0.5
xmm2             8     8     8     2
            ------------------------
xmm1             3     2     1  -1.5
```

Only lane 0 changes. Lanes 1 to 3 of `xmm1` stay as they were, and lanes 1 to 3 of `xmm2` don't
affect the result.

## Related

- [`vsubss`](vsubss.md) -- the VEX and EVEX forms.
- [`subps`](subps.md) -- subtracts all four packed single precision values.
- [`subsd`](subsd.md) -- subtracts the low double precision value.
- [`addss`](addss.md) -- adds.
