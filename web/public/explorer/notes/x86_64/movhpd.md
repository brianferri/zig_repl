# `movhpd` -- **Mov**e **H**igh **P**acked **D**ouble Precision Floating-Point Value

[MOVHPD -- Move High Packed Double Precision Floating-Point Value](sdm/movhpd.md)

## Opcodes

| Opcode        | Instruction        | CPUID | Description                                                                   |
| ------------- | ------------------ | ----- | ----------------------------------------------------------------------------- |
| `66 0F 16 /r` | `MOVHPD xmm1, m64` | SSE2  | Move double precision floating-point value from m64 to high quadword of xmm1. |
| `66 0F 17 /r` | `MOVHPD m64, xmm1` | SSE2  | Move double precision floating-point value from high quadword of xmm1 to m64. |

For the load `movhpd xmm1, m64`, lane 0 on the right, the value at `m64` lands in lane 1:

```
lane           1   0
xmm1          a1  a0
m64               m0
            --------
xmm1          m0  a0
```

Lane 0 stays as it was. The store, `movhpd m64, xmm1`, writes lane 1 to `m64`.

## Related

- [`vmovhpd`](vmovhpd.md) -- the VEX and EVEX forms.
- [`movlpd`](movlpd.md) -- moves the low quadword.
- [`movhps`](movhps.md) -- moves two single precision values to or from the high quadword.
