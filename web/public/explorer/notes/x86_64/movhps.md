# `movhps` -- **Mov**e **H**igh **P**acked **S**ingle Precision Floating-Point Values

[MOVHPS -- Move High Packed Single Precision Floating-Point Values](sdm/movhps.md)

## Opcodes

| Opcode        | Instruction        | CPUID | Description                                                                               |
| ------------- | ------------------ | ----- | ----------------------------------------------------------------------------------------- |
| `NP 0F 16 /r` | `MOVHPS xmm1, m64` | SSE   | Move two packed single precision floating-point values from m64 to high quadword of xmm1. |
| `NP 0F 17 /r` | `MOVHPS m64, xmm1` | SSE   | Move two packed single precision floating-point values from high quadword of xmm1 to m64. |

For the load `movhps xmm1, m64`, lane 0 on the right, the two values at `m64` land in lanes 2
and 3:

```
lane           3   2   1   0
xmm1          a3  a2  a1  a0
m64                   m1  m0
            ----------------
xmm1          m1  m0  a1  a0
```

Lanes 0 and 1 stay as they were. The store, `movhps m64, xmm1`, writes lanes 2 and 3 to `m64`.

## Related

- [`vmovhps`](vmovhps.md) -- the VEX and EVEX forms.
- [`movlps`](movlps.md) -- moves the low quadword.
- [`movhpd`](movhpd.md) -- moves the high double precision value.
- [`movhlps`](movhlps.md) -- moves the high quadword of a register to the low one.
