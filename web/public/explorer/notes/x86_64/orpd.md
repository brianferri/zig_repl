# `orpd` -- Bitwise Logical **OR** of **P**acked **D**ouble Precision Floating-Point Values

[ORPD -- Bitwise Logical OR of Packed Double Precision Floating-Point Values](sdm/orpd.md)

## Opcodes

| Opcode       | Instruction            | CPUID | Description                                                                                          |
| ------------ | ---------------------- | ----- | ---------------------------------------------------------------------------------------------------- |
| `66 0F 56/r` | `ORPD xmm1, xmm2/m128` | SSE2  | Return the bitwise logical OR of packed double precision floating-point values in xmm1 and xmm2/mem. |

For `orpd xmm1, xmm2` with only the sign bit set in each lane of `xmm2`, the register rows in hex
and the `(value)` rows giving the double precision values they encode, lane 0 on the right:

```
lane                            1                 0
xmm1 (value)                    2              -1.5
xmm1             4000000000000000  bff8000000000000
xmm2             8000000000000000  8000000000000000
               ------------------------------------
xmm1             c000000000000000  bff8000000000000
xmm1 (value)                   -2              -1.5
```

Setting each sign bit makes every lane negative; a lane that already was stays as it was.

## Related

- [`vorpd`](vorpd.md) -- the VEX and EVEX forms.
- [`orps`](orps.md) -- the single precision version.
- [`andpd`](andpd.md), [`xorpd`](xorpd.md) -- the other bitwise operations.
