# `fincstp` -- **F**PU **Inc**rement **St**ack-Top **P**ointer

[FINCSTP -- Increment Stack-Top Pointer](sdm/fincstp.md)

## Opcodes

| Opcode  | Instruction | Description                                         |
| ------- | ----------- | --------------------------------------------------- |
| `D9 F7` | `FINCSTP`   | Increment the TOP field in the FPU status register. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.6, lists it
as "Increment FPU register stack pointer".

With 2.0 loaded and then 8.0, the physical registers on the left with R7 on top, `fincstp` moves TOP
up by 1:

```
register  before fincstp        after fincstp
R7             2.0  ST(1)            2.0  ST(0)
R6             8.0  ST(0)            8.0  ST(7)
TOP              6                     7
```

R6 still contains 8.0, tagged valid, and is now ST(7); a pop would also have marked it empty.

## Related

- [`fdecstp`](fdecstp.md) -- decrements the pointer.
- [`ffree`](ffree.md) -- marks a register empty, the half of a pop this one leaves out.
