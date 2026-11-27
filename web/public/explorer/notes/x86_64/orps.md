# `orps` -- Bitwise Logical **OR** of **P**acked **S**ingle Precision Floating-Point Values

[ORPS -- Bitwise Logical OR of Packed Single Precision Floating-Point Values](sdm/orps.md)

## Opcodes

| Opcode        | Instruction            | CPUID | Description                                                                                          |
| ------------- | ---------------------- | ----- | ---------------------------------------------------------------------------------------------------- |
| `NP 0F 56 /r` | `ORPS xmm1, xmm2/m128` | SSE   | Return the bitwise logical OR of packed single precision floating-point values in xmm1 and xmm2/mem. |

For `orps xmm1, xmm2` with only the sign bit set in each lane of `xmm2`, the register rows in hex
and the `(value)` rows giving the single precision values they encode, lane 0 on the right:

```
lane                    3         2         1         0
xmm1 (value)            3      -0.5         2      -1.5
xmm1             40400000  bf000000  40000000  bfc00000
xmm2             80000000  80000000  80000000  80000000
               ----------------------------------------
xmm1             c0400000  bf000000  c0000000  bfc00000
xmm1 (value)           -3      -0.5        -2      -1.5
```

Setting each sign bit makes every lane negative; lanes that already were stay as they were.

## Related

- [`vorps`](vorps.md) -- the VEX and EVEX forms.
- [`orpd`](orpd.md) -- the same on packed double precision values.
- [`andps`](andps.md), [`xorps`](xorps.md) -- the other bitwise operations.
- [`por`](por.md) -- the integer OR.
