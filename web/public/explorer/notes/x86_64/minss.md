# `minss` -- Return **Min**imum **S**calar **S**ingle Precision Floating-Point Value

[MINSS -- Return Minimum Scalar Single Precision Floating-Point Value](sdm/minss.md)

## Opcodes

| Opcode        | Instruction           | CPUID | Description                                                                                |
| ------------- | --------------------- | ----- | ------------------------------------------------------------------------------------------ |
| `F3 0F 5D /r` | `MINSS xmm1,xmm2/m32` | SSE   | Return the minimum scalar single precision floating-point value between xmm2/m32 and xmm1. |

For `minss xmm1, xmm2`, lane 0 on the right:

```
lane             3     2     1     0
xmm1             4     4     4     0
xmm2             1     1     1    -0
            ------------------------
xmm1             4     4     4    -0
```

Lane 0 compares two zeros and returns the `xmm2` one, -0. Lanes 1 to 3 of `xmm1` stay as they were.

## Related

- [`vminss`](vminss.md) -- the VEX and EVEX forms.
- [`minps`](minps.md) -- the minimum of all four packed single precision values.
- [`minsd`](minsd.md) -- the minimum of the low double precision values.
- [`maxss`](maxss.md) -- the maximum.
