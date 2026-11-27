# `unpckhpd` -- **Unp**a**ck** and Interleave **H**igh **P**acked **D**ouble Precision Floating-Point Values

[UNPCKHPD -- Unpack and Interleave High Packed Double Precision Floating-Point
Values](sdm/unpckhpd.md)

## Opcodes

| Opcode        | Instruction                | CPUID | Description                                                                                               |
| ------------- | -------------------------- | ----- | --------------------------------------------------------------------------------------------------------- |
| `66 0F 15 /r` | `UNPCKHPD xmm1, xmm2/m128` | SSE2  | Unpacks and Interleaves double precision floating-point values from high quadwords of xmm1 and xmm2/m128. |

For `unpckhpd xmm1, xmm2`, quadword 0 on the right, the high value of `xmm1` goes low and the high
value of `xmm2` goes high:

```
qword            1     0
xmm1            a1    a0
xmm2            b1    b0
            ------------
xmm1            b1    a1
```

## Related

- [`vunpckhpd`](vunpckhpd.md) -- the VEX and EVEX forms.
- [`unpcklpd`](unpcklpd.md) -- interleaves the low values.
- [`unpckhps`](unpckhps.md) -- interleaves high single precision values.
- [`punpckhqdq`](punpckhqdq.md) -- interleaves high-order quadword integers.
