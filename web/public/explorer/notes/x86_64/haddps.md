# `haddps` -- **H**orizontal **Add**, **P**acked **S**ingle Precision Floating-Point

[HADDPS -- Packed Single Precision Floating-Point Horizontal Add](sdm/haddps.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                          |
| ------------- | ------------------------ | ----- | ------------------------------------------------------------------------------------ |
| `F2 0F 7C /r` | `HADDPS xmm1, xmm2/m128` | SSE3  | Horizontal add packed single precision floating-point values from xmm2/m128 to xmm1. |

Each result element is the sum of two adjacent elements: the low two come from the destination's
pairs, the high two from the source's.

For `haddps xmm1, xmm2`, naming the elements of `xmm1` a0 to a3 and those of `xmm2` b0 to b3,
lane 0 on the right:

```
lane              3      2      1      0
xmm1 (a)          4      3      2      1
xmm2 (b)         40     30     20     10
            ----------------------------
computes      b3+b2  b1+b0  a3+a2  a1+a0
xmm1             70     30      7      3
```

## Related

- [`vhaddps`](vhaddps.md) -- the VEX form.
- [`haddpd`](haddpd.md) -- the double precision version.
- [`hsubps`](hsubps.md) -- subtracts horizontally.
- [`phaddd`](phaddd.md) -- the doubleword integer counterpart.
