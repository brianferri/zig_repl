# `xorpd` -- Bitwise Logical **XOR** of **P**acked **D**ouble Precision Floating-Point Values

[XORPD -- Bitwise Logical XOR of Packed Double Precision Floating-Point Values](sdm/xorpd.md)

## Opcodes

| Opcode       | Instruction             | CPUID | Description                                                                                           |
| ------------ | ----------------------- | ----- | ----------------------------------------------------------------------------------------------------- |
| `66 0F 57/r` | `XORPD xmm1, xmm2/m128` | SSE2  | Return the bitwise logical XOR of packed double precision floating-point values in xmm1 and xmm2/mem. |

For `xorpd xmm1, xmm2` with only the sign bit set in each lane of `xmm2`, the register rows in hex
and the `(value)` rows giving the double precision values they encode, lane 0 on the right:

```
lane                            1                 0
xmm1 (value)                    2              -1.5
xmm1             4000000000000000  bff8000000000000
xmm2             8000000000000000  8000000000000000
               ------------------------------------
xmm1             c000000000000000  3ff8000000000000
xmm1 (value)                   -2               1.5
```

Flipping each sign bit negates every lane.

## Related

- [`vxorpd`](vxorpd.md) -- the VEX and EVEX forms.
- [`xorps`](xorps.md) -- the single precision version.
- [`andpd`](andpd.md), [`orpd`](orpd.md) -- the other bitwise operations.
