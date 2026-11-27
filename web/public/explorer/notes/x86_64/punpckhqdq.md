# `punpckhqdq` -- **Unp**a**ck** and Interleave **H**igh-Order **Q**uadwords

[PUNPCKHBW/PUNPCKHWD/PUNPCKHDQ/PUNPCKHQDQ -- Unpack High Data](sdm/punpckhbw.md)

## Opcodes

| Opcode        | Instruction                  | CPUID | Description                                                                   |
| ------------- | ---------------------------- | ----- | ----------------------------------------------------------------------------- |
| `66 0F 6D /r` | `PUNPCKHQDQ xmm1, xmm2/m128` | SSE2  | Unpack and interleave high-order quadwords from xmm1 and xmm2/m128 into xmm1. |

The SDM doesn't spell out the `p` or the `dq`.

For `punpckhqdq xmm1, xmm2`, quadword 0 on the right, the high quadword of `xmm1` goes low and the
high quadword of `xmm2` goes high:

```
qword            1     0
xmm1            a1    a0
xmm2            b1    b0
            ------------
xmm1            b1    a1
```

## Related

- [`vpunpckhqdq`](vpunpckhqdq.md) -- the VEX and EVEX forms.
- [`punpcklqdq`](punpcklqdq.md) -- interleaves the low-order quadwords.
- [`punpckhdq`](punpckhdq.md) -- interleaves high-order doublewords.
- [`unpckhpd`](unpckhpd.md) -- interleaves high-order double precision values.
