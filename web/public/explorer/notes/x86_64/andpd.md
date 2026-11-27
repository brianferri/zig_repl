# `andpd` -- Bitwise Logical **AND** of **P**acked **D**ouble Precision Floating-Point Values

[ANDPD -- Bitwise Logical AND of Packed Double Precision Floating-Point Values](sdm/andpd.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                                           |
| ------------- | ----------------------- | ----- | ----------------------------------------------------------------------------------------------------- |
| `66 0F 54 /r` | `ANDPD xmm1, xmm2/m128` | SSE2  | Return the bitwise logical AND of packed double precision floating-point values in xmm1 and xmm2/mem. |

For `andpd xmm1, xmm2` with every bit but the sign bit set in each lane of `xmm2`, the register
rows in hex and the `(value)` rows giving the double precision values they encode, lane 0 on the
right:

```
lane                            1                 0
xmm1 (value)                    2              -1.5
xmm1             4000000000000000  bff8000000000000
xmm2             7fffffffffffffff  7fffffffffffffff
               ------------------------------------
xmm1             4000000000000000  3ff8000000000000
xmm1 (value)                    2               1.5
```

Clearing each sign bit leaves the absolute value of every lane.

## Related

- [`vandpd`](vandpd.md) -- the VEX and EVEX forms.
- [`andps`](andps.md) -- the single precision version.
- [`andnpd`](andnpd.md) -- inverts the first operand before the AND.
- [`orpd`](orpd.md), [`xorpd`](xorpd.md) -- the other bitwise operations.
