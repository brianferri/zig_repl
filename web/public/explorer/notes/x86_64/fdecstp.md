# `fdecstp` -- **F**PU **Dec**rement **St**ack-Top **P**ointer

[FDECSTP -- Decrement Stack-Top Pointer](sdm/fdecstp.md)

## Opcodes

| Opcode  | Instruction | Description                             |
| ------- | ----------- | --------------------------------------- |
| `D9 F6` | `FDECSTP`   | Decrement TOP field in FPU status word. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists it
as "Decrement FPU register stack pointer".

With 2.0 loaded and then 8.0, the physical registers on the left with R7 on top, `fdecstp` moves TOP
down by 1:

```
register  before fdecstp        after fdecstp
R7             2.0  ST(1)            2.0  ST(2)
R6             8.0  ST(0)            8.0  ST(1)
R5           empty  ST(7)          empty  ST(0)
TOP              6                     5
```

The values stay in their registers and the names move: ST(0) is now the empty R5.

## Related

- [`fincstp`](fincstp.md) -- increments the pointer.
- [`ffree`](ffree.md) -- marks a register empty.
