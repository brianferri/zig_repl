# `xorps` -- Bitwise Logical **XOR** of **P**acked **S**ingle Precision Floating-Point Values

[XORPS -- Bitwise Logical XOR of Packed Single Precision Floating-Point Values](sdm/xorps.md)

## Opcodes

| Opcode        | Instruction             | CPUID | Description                                                                                           |
| ------------- | ----------------------- | ----- | ----------------------------------------------------------------------------------------------------- |
| `NP 0F 57 /r` | `XORPS xmm1, xmm2/m128` | SSE   | Return the bitwise logical XOR of packed single precision floating-point values in xmm1 and xmm2/mem. |

For `xorps xmm1, xmm2` with only the sign bit set in each lane of `xmm2`, the register rows in hex
and the `(value)` rows giving the single precision values they encode, lane 0 on the right:

```
lane                    3         2         1         0
xmm1 (value)            3      -0.5         2      -1.5
xmm1             40400000  bf000000  40000000  bfc00000
xmm2             80000000  80000000  80000000  80000000
               ----------------------------------------
xmm1             c0400000  3f000000  c0000000  3fc00000
xmm1 (value)           -3       0.5        -2       1.5
```

Flipping each sign bit negates every lane.

## Related

- [`vxorps`](vxorps.md) -- the VEX and EVEX forms.
- [`xorpd`](xorpd.md) -- the same on packed double precision values.
- [`andps`](andps.md), [`orps`](orps.md) -- the other bitwise operations.
- [`pxor`](pxor.md) -- the integer XOR.
