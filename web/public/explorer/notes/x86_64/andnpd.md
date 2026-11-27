# `andnpd` -- Bitwise Logical **AND** **N**OT of **P**acked **D**ouble Precision Floating-Point Values

[ANDNPD -- Bitwise Logical AND NOT of Packed Double Precision Floating-Point Values](sdm/andnpd.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                                               |
| ------------- | ------------------------ | ----- | --------------------------------------------------------------------------------------------------------- |
| `66 0F 55 /r` | `ANDNPD xmm1, xmm2/m128` | SSE2  | Return the bitwise logical AND NOT of packed double precision floating-point values in xmm1 and xmm2/mem. |

For `andnpd xmm1, xmm2` with only the sign bit set in each lane of `xmm1`, the register rows in
hex and the `(value)` rows giving the double precision values they encode, lane 0 on the right,
`xmm1` is inverted before the AND:

```
lane                            1                 0
xmm1             8000000000000000  8000000000000000
NOT xmm1         7fffffffffffffff  7fffffffffffffff
xmm2             4000000000000000  bff8000000000000
xmm2 (value)                    2              -1.5
               ------------------------------------
xmm1             4000000000000000  3ff8000000000000
xmm1 (value)                    2               1.5
```

The inverted sign mask clears each sign bit of `xmm2`, and the absolute values replace the mask in
`xmm1`.

## Related

- [`vandnpd`](vandnpd.md) -- the VEX and EVEX forms.
- [`andnps`](andnps.md) -- the single precision version.
- [`andpd`](andpd.md) -- ANDs the operands as they are.
