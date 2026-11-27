# `movlps` -- **Mov**e **L**ow **P**acked **S**ingle Precision Floating-Point Values

[MOVLPS -- Move Low Packed Single Precision Floating-Point Values](sdm/movlps.md)

## Opcodes

| Opcode        | Instruction        | CPUID | Description                                                                              |
| ------------- | ------------------ | ----- | ---------------------------------------------------------------------------------------- |
| `NP 0F 12 /r` | `MOVLPS xmm1, m64` | SSE   | Move two packed single precision floating-point values from m64 to low quadword of xmm1. |
| `0F 13/r`     | `MOVLPS m64, xmm1` | SSE   | Move two packed single precision floating-point values from low quadword of xmm1 to m64. |

For the load `movlps xmm1, m64`, lane 0 on the right, the two values at `m64` land in lanes 0
and 1:

```
lane           3   2   1   0
xmm1          a3  a2  a1  a0
m64                   m1  m0
            ----------------
xmm1          a3  a2  m1  m0
```

Lanes 2 and 3 stay as they were. The store, `movlps m64, xmm1`, writes lanes 0 and 1 to `m64`.

## Related

- [`vmovlps`](vmovlps.md) -- the VEX and EVEX forms.
- [`movhps`](movhps.md) -- moves the high quadword.
- [`movlpd`](movlpd.md) -- moves the low double precision value.
- [`movhlps`](movhlps.md) -- the same opcode, `0F 12`, with a register operand.
