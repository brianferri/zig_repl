# `addsubps` -- **Add**/**Sub**tract, **P**acked **S**ingle Precision Floating-Point

[ADDSUBPS -- Packed Single Precision Floating-Point Add/Subtract](sdm/addsubps.md)

## Opcodes

| Opcode        | Instruction                | CPUID | Description                                                                 |
| ------------- | -------------------------- | ----- | --------------------------------------------------------------------------- |
| `F2 0F D0 /r` | `ADDSUBPS xmm1, xmm2/m128` | SSE3  | Add/subtract single precision floating-point values from xmm2/m128 to xmm1. |

Elements 0 and 2 of the result are differences and elements 1 and 3 are sums.

For `addsubps xmm1, xmm2`, lane 0 on the right:

```
lane            3    2    1    0
xmm1            8    6    4    2
op              +    -    +    -
xmm2            1  1.5    3  0.5
            --------------------
xmm1            9  4.5    7  1.5
```

## Related

- [`vaddsubps`](vaddsubps.md) -- the VEX form.
- [`addsubpd`](addsubpd.md) -- the double precision version.
- [`addps`](addps.md), [`subps`](subps.md) -- add or subtract every element.
- [`haddps`](haddps.md) -- adds the elements within each operand.
