# `andps` -- Bitwise Logical **AND** of **P**acked **S**ingle Precision Floating-Point Values

[ANDPS -- Bitwise Logical AND of Packed Single Precision Floating-Point Values](sdm/andps.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                                           |
| ------------- | ----------------------- | ----- | ----------------------------------------------------------------------------------------------------- |
| `NP 0F 54 /r` | `ANDPS xmm1, xmm2/m128` | SSE   | Return the bitwise logical AND of packed single precision floating-point values in xmm1 and xmm2/mem. |

For `andps xmm1, xmm2` with every bit but the sign bit set in each lane of `xmm2`, the register
rows in hex and the `(value)` rows giving the single precision values they encode, lane 0 on the
right:

```
lane                    3         2         1         0
xmm1 (value)            3      -0.5         2      -1.5
xmm1             40400000  bf000000  40000000  bfc00000
xmm2             7fffffff  7fffffff  7fffffff  7fffffff
               ----------------------------------------
xmm1             40400000  3f000000  40000000  3fc00000
xmm1 (value)            3       0.5         2       1.5
```

Clearing each sign bit leaves the absolute value of every lane.

## Related

- [`vandps`](vandps.md) -- the VEX and EVEX forms.
- [`andpd`](andpd.md) -- the same on packed double precision values.
- [`andnps`](andnps.md) -- inverts the first operand before the AND.
- [`orps`](orps.md), [`xorps`](xorps.md) -- the other bitwise operations.
- [`pand`](pand.md) -- the integer AND.
