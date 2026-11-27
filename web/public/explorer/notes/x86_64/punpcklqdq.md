# `punpcklqdq` -- **Unp**a**ck** **L**ow-Order **Q**uadword

[PUNPCKLBW/PUNPCKLWD/PUNPCKLDQ/PUNPCKLQDQ -- Unpack Low Data](sdm/punpcklbw.md)

## Opcodes

| Opcode        | Instruction                  | CPUID | Description                                                               |
| ------------- | ---------------------------- | ----- | ------------------------------------------------------------------------- |
| `66 0F 6C /r` | `PUNPCKLQDQ xmm1, xmm2/m128` | SSE2  | Interleave low-order quadword from xmm1 and xmm2/m128 into xmm1 register. |

The name joins the SDM's title, "Unpack Low Data", and its row, "Interleave low-order quadword".
The SDM doesn't spell out the `p` or the `dq`.

For `punpcklqdq xmm1, xmm2`, quadword 0 on the right, the low quadword of `xmm1` stays low and the
low quadword of `xmm2` goes high:

```
qword            1     0
xmm1            a1    a0
xmm2            b1    b0
            ------------
xmm1            b0    a0
```

## Related

- [`vpunpcklqdq`](vpunpcklqdq.md) -- the VEX and EVEX forms.
- [`punpckhqdq`](punpckhqdq.md) -- interleaves the high-order quadwords.
- [`punpckldq`](punpckldq.md) -- interleaves low-order doublewords.
- [`unpcklpd`](unpcklpd.md) -- interleaves low-order double precision values.
