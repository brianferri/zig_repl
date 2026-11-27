# `movlhps` -- **Mov**e **L**ow to **H**igh, **P**acked **S**ingle Precision Floating-Point Values

[MOVLHPS -- Move Packed Single Precision Floating-Point Values Low to High](sdm/movlhps.md)

## Opcodes

| Opcode        | Instruction          | CPUID | Description                                                                                                |
| ------------- | -------------------- | ----- | ---------------------------------------------------------------------------------------------------------- |
| `NP 0F 16 /r` | `MOVLHPS xmm1, xmm2` | SSE   | Move two packed single precision floating-point values from low quadword of xmm2 to high quadword of xmm1. |

The name reads the SDM's title with "Low to High" moved up, where the mnemonic puts its `lh`.

For `movlhps xmm1, xmm2`, lane 0 on the right, the low two lanes of `xmm2` land in the high two
of `xmm1`:

```
lane           3   2   1   0
xmm1          a3  a2  a1  a0
xmm2          b3  b2  b1  b0
            ----------------
xmm1          b1  b0  a1  a0
```

Lanes 0 and 1 of `xmm1` stay as they were.

## Related

- [`vmovlhps`](vmovlhps.md) -- the VEX and EVEX forms.
- [`movhlps`](movhlps.md) -- moves the high quadword to the low one.
- [`movhps`](movhps.md) -- the same opcode, `0F 16`, with a memory operand.
