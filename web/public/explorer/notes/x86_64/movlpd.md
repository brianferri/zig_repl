# `movlpd` -- **Mov**e **L**ow **P**acked **D**ouble Precision Floating-Point Value

[MOVLPD -- Move Low Packed Double Precision Floating-Point Value](sdm/movlpd.md)

## Opcodes

| Opcode        | Instruction        | CPUID | Description                                                                  |
| ------------- | ------------------ | ----- | ---------------------------------------------------------------------------- |
| `66 0F 12 /r` | `MOVLPD xmm1, m64` | SSE2  | Move double precision floating-point value from m64 to low quadword of xmm1. |
| `66 0F 13/r`  | `MOVLPD m64, xmm1` | SSE2  | Move double precision floating-point value from low quadword of xmm1 to m64. |

For the load `movlpd xmm1, m64`, lane 0 on the right, the value at `m64` lands in lane 0:

```
lane           1   0
xmm1          a1  a0
m64               m0
            --------
xmm1          a1  m0
```

Lane 1 stays as it was. The store, `movlpd m64, xmm1`, writes lane 0 to `m64`.

## Related

- [`vmovlpd`](vmovlpd.md) -- the VEX and EVEX forms.
- [`movhpd`](movhpd.md) -- moves the high quadword.
- [`movlps`](movlps.md) -- moves two single precision values to or from the low quadword.
