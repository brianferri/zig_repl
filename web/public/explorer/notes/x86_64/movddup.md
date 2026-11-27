# `movddup` -- **Mov**e **D**ouble Precision Floating-Point Value and **Dup**licate

[MOVDDUP -- Replicate Double Precision Floating-Point Values](sdm/movddup.md)

## Opcodes

| Opcode        | Instruction              | CPUID | Description                                                                       |
| ------------- | ------------------------ | ----- | --------------------------------------------------------------------------------- |
| `F2 0F 12 /r` | `MOVDDUP xmm1, xmm2/m64` | SSE3  | Move double precision floating-point value from xmm2/m64 and duplicate into xmm1. |

The name follows the opcode-table description.

For `movddup xmm1, xmm2`, quadword 0 on the right:

```
qword            1     0
xmm2            a1    a0
            ------------
xmm1            a0    a0
```

The low value fills both quadwords, and a1 doesn't reach the result.

## Related

- [`vmovddup`](vmovddup.md) -- the VEX form.
- [`movsldup`](movsldup.md), [`movshdup`](movshdup.md) -- duplicate single precision elements.
- [`unpcklpd`](unpcklpd.md) -- interleaves the low elements of two operands.
