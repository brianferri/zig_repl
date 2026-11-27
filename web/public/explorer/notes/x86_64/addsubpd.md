# `addsubpd` -- **Add**/**Sub**tract, **P**acked **D**ouble Precision Floating-Point

[ADDSUBPD -- Packed Double Precision Floating-Point Add/Subtract](sdm/addsubpd.md)

## Opcodes

| Opcode        | Instruction                | CPUID | Description                                                                 |
| ------------- | -------------------------- | ----- | --------------------------------------------------------------------------- |
| `66 0F D0 /r` | `ADDSUBPD xmm1, xmm2/m128` | SSE3  | Add/subtract double precision floating-point values from xmm2/m128 to xmm1. |

The low element of the result is the difference of the low elements and the high element is the
sum of the high elements.

For `addsubpd xmm1, xmm2`, lane 0 on the right:

```
lane            1    0
xmm1            4    2
op              +    -
xmm2            3  0.5
            ----------
xmm1            7  1.5
```

## Related

- [`vaddsubpd`](vaddsubpd.md) -- the VEX form.
- [`addsubps`](addsubps.md) -- the single precision version.
- [`addpd`](addpd.md), [`subpd`](subpd.md) -- add or subtract every element.
- [`haddpd`](haddpd.md) -- adds the elements within each operand.
