# `sqrtsd` -- Compute **Sq**uare **R**oo**t** of **S**calar **D**ouble Precision Floating-Point Value

[SQRTSD -- Compute Square Root of Scalar Double Precision Floating-Point Value](sdm/sqrtsd.md)

## Opcodes

| Opcode       | Instruction            | CPUID | Description                                                                                                       |
| ------------ | ---------------------- | ----- | ----------------------------------------------------------------------------------------------------------------- |
| `F2 0F 51/r` | `SQRTSD xmm1,xmm2/m64` | SSE2  | Computes square root of the low double precision floating-point value in xmm2/m64 and stores the results in xmm1. |

For `sqrtsd xmm1, xmm2`, lane 0 on the right:

```
lane             1     0
xmm1            -2     7
xmm2             3   121
            ------------
xmm1            -2    11
```

Lane 0 takes the square root of the `xmm2` value. Lane 1 of `xmm1` stays as it was.

## Related

- [`vsqrtsd`](vsqrtsd.md) -- the VEX and EVEX forms.
- [`sqrtpd`](sqrtpd.md) -- square roots of every packed double precision value.
- [`sqrtss`](sqrtss.md) -- the square root of the low single precision value.
