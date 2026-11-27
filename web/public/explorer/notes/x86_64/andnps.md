# `andnps` -- Bitwise Logical **AND** **N**OT of **P**acked **S**ingle Precision Floating-Point Values

[ANDNPS -- Bitwise Logical AND NOT of Packed Single Precision Floating-Point Values](sdm/andnps.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                                               |
| ------------- | ------------------------ | ----- | --------------------------------------------------------------------------------------------------------- |
| `NP 0F 55 /r` | `ANDNPS xmm1, xmm2/m128` | SSE   | Return the bitwise logical AND NOT of packed single precision floating-point values in xmm1 and xmm2/mem. |

For `andnps xmm1, xmm2` with only the sign bit set in each lane of `xmm1`, the register rows in
hex and the `(value)` rows giving the single precision values they encode, lane 0 on the right,
`xmm1` is inverted before the AND:

```
lane                    3         2         1         0
xmm1             80000000  80000000  80000000  80000000
NOT xmm1         7fffffff  7fffffff  7fffffff  7fffffff
xmm2             40400000  bf000000  40000000  bfc00000
xmm2 (value)            3      -0.5         2      -1.5
               ----------------------------------------
xmm1             40400000  3f000000  40000000  3fc00000
xmm1 (value)            3       0.5         2       1.5
```

The inverted sign mask clears each sign bit of `xmm2`, and the absolute values replace the mask in
`xmm1`.

## Related

- [`vandnps`](vandnps.md) -- the VEX and EVEX forms.
- [`andnpd`](andnpd.md) -- the same on packed double precision values.
- [`andps`](andps.md) -- ANDs the operands as they are.
- [`pandn`](pandn.md) -- the integer AND NOT.
