# `unpcklpd` -- **Unp**a**ck** and Interleave **L**ow **P**acked **D**ouble Precision Floating-Point Values

[UNPCKLPD -- Unpack and Interleave Low Packed Double Precision Floating-Point
Values](sdm/unpcklpd.md)

## Opcodes

| Opcode        | Instruction                | CPUID | Description                                                                                              |
| ------------- | -------------------------- | ----- | -------------------------------------------------------------------------------------------------------- |
| `66 0F 14 /r` | `UNPCKLPD xmm1, xmm2/m128` | SSE2  | Unpacks and Interleaves double precision floating-point values from low quadwords of xmm1 and xmm2/m128. |

For `unpcklpd xmm1, xmm2`, quadword 0 on the right, the low value of `xmm1` stays low and the low
value of `xmm2` goes high:

```
qword            1     0
xmm1            a1    a0
xmm2            b1    b0
            ------------
xmm1            b0    a0
```

## Related

- [`vunpcklpd`](vunpcklpd.md) -- the VEX and EVEX forms.
- [`unpckhpd`](unpckhpd.md) -- interleaves the high values.
- [`unpcklps`](unpcklps.md) -- interleaves low single precision values.
- [`punpcklqdq`](punpcklqdq.md) -- interleaves low-order quadword integers.
