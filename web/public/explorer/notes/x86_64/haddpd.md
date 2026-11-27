# `haddpd` -- **H**orizontal **Add**, **P**acked **D**ouble Precision Floating-Point

[HADDPD -- Packed Double Precision Floating-Point Horizontal Add](sdm/haddpd.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                          |
| ------------- | ------------------------ | ----- | ------------------------------------------------------------------------------------ |
| `66 0F 7C /r` | `HADDPD xmm1, xmm2/m128` | SSE3  | Horizontal add packed double precision floating-point values from xmm2/m128 to xmm1. |

"Horizontal" means the two elements of one operand are added to each other: the low element of the
result is the sum of the destination's elements, the high element the sum of the source's.

For `haddpd xmm1, xmm2`, naming the elements of `xmm1` a0 and a1 and those of `xmm2` b0 and b1,
lane 0 on the right:

```
lane              1      0
xmm1 (a)          2      1
xmm2 (b)         20     10
            --------------
computes      b1+b0  a1+a0
xmm1             30      3
```

## Related

- [`vhaddpd`](vhaddpd.md) -- the VEX form.
- [`haddps`](haddps.md) -- the single precision version.
- [`hsubpd`](hsubpd.md) -- subtracts horizontally.
- [`addpd`](addpd.md) -- adds element by element.
