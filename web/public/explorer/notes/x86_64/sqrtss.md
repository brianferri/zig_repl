# `sqrtss` -- Compute **Sq**uare **R**oo**t** of **S**calar **S**ingle Precision Value

[SQRTSS -- Compute Square Root of Scalar Single Precision Value](sdm/sqrtss.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                                                       |
| ------------- | ----------------------- | ----- | ----------------------------------------------------------------------------------------------------------------- |
| `F3 0F 51 /r` | `SQRTSS xmm1, xmm2/m32` | SSE   | Computes square root of the low single precision floating-point value in xmm2/m32 and stores the results in xmm1. |

For `sqrtss xmm1, xmm2`, lane 0 on the right:

```
lane               3       2       1       0
xmm1               9       9       9       9
xmm2               1       1       1  0.5625
            --------------------------------
xmm1               9       9       9    0.75
```

Lane 0 takes the square root of the `xmm2` value. Lanes 1 to 3 of `xmm1` stay as they were.

## Related

- [`vsqrtss`](vsqrtss.md) -- the VEX and EVEX forms.
- [`sqrtps`](sqrtps.md) -- square roots of all four packed single precision values.
- [`sqrtsd`](sqrtsd.md) -- the square root of the low double precision value.
