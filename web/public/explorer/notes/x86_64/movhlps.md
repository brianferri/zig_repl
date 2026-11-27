# `movhlps` -- **Mov**e **H**igh to **L**ow, **P**acked **S**ingle Precision Floating-Point Values

[MOVHLPS -- Move Packed Single Precision Floating-Point Values High to Low](sdm/movhlps.md)

## Opcodes

| Opcode        | Instruction          | CPUID | Description                                                                                                |
| ------------- | -------------------- | ----- | ---------------------------------------------------------------------------------------------------------- |
| `NP 0F 12 /r` | `MOVHLPS xmm1, xmm2` | SSE   | Move two packed single precision floating-point values from high quadword of xmm2 to low quadword of xmm1. |

The name reads the SDM's title with "High to Low" moved up, where the mnemonic puts its `hl`.

For `movhlps xmm1, xmm2`, lane 0 on the right, the high two lanes of `xmm2` land in the low two
of `xmm1`:

```
lane           3   2   1   0
xmm1          a3  a2  a1  a0
xmm2          b3  b2  b1  b0
            ----------------
xmm1          a3  a2  b3  b2
```

Lanes 2 and 3 of `xmm1` stay as they were.

## Related

- [`vmovhlps`](vmovhlps.md) -- the VEX and EVEX forms.
- [`movlhps`](movlhps.md) -- moves the low quadword to the high one.
- [`movhps`](movhps.md) -- moves the high quadword to or from memory.
