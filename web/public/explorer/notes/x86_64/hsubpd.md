# `hsubpd` -- **H**orizontal **Sub**tract, **P**acked **D**ouble Precision Floating-Point

[HSUBPD -- Packed Double Precision Floating-Point Horizontal Subtract](sdm/hsubpd.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                               |
| ------------- | ------------------------ | ----- | ----------------------------------------------------------------------------------------- |
| `66 0F 7D /r` | `HSUBPD xmm1, xmm2/m128` | SSE3  | Horizontal subtract packed double precision floating-point values from xmm2/m128 to xmm1. |

The low element of the result is the destination's low element minus its high element, and the
high element is the same difference taken within the source.

For `hsubpd xmm1, xmm2`, naming the elements of `xmm1` a0 and a1 and those of `xmm2` b0 and b1,
lane 0 on the right:

```
lane              1      0
xmm1 (a)          2      8
xmm2 (b)         20     80
            --------------
computes      b0-b1  a0-a1
xmm1             60      6
```

## Related

- [`vhsubpd`](vhsubpd.md) -- the VEX form.
- [`hsubps`](hsubps.md) -- the single precision version.
- [`haddpd`](haddpd.md) -- adds horizontally.
- [`subpd`](subpd.md) -- subtracts element by element.
