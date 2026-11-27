# `hsubps` -- **H**orizontal **Sub**tract, **P**acked **S**ingle Precision Floating-Point

[HSUBPS -- Packed Single Precision Floating-Point Horizontal Subtract](sdm/hsubps.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                               |
| ------------- | ------------------------ | ----- | ----------------------------------------------------------------------------------------- |
| `F2 0F 7D /r` | `HSUBPS xmm1, xmm2/m128` | SSE3  | Horizontal subtract packed single precision floating-point values from xmm2/m128 to xmm1. |

Each result element is an even-numbered element minus the odd-numbered element above it: the low
two come from the destination's pairs, the high two from the source's.

For `hsubps xmm1, xmm2`, naming the elements of `xmm1` a0 to a3 and those of `xmm2` b0 to b3,
lane 0 on the right:

```
lane              3      2      1      0
xmm1 (a)          1      5      2      8
xmm2 (b)         10     40     20     80
            ----------------------------
computes      b2-b3  b0-b1  a2-a3  a0-a1
xmm1             30     60      4      6
```

## Related

- [`vhsubps`](vhsubps.md) -- the VEX form.
- [`hsubpd`](hsubpd.md) -- the double precision version.
- [`haddps`](haddps.md) -- adds horizontally.
- [`phsubd`](phsubd.md) -- the doubleword integer counterpart.
