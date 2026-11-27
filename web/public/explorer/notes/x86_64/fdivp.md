# `fdivp` -- **F**loating-Point **Div**ide and **P**op

[FDIV/FDIVP/FIDIV -- Divide](sdm/fdiv.md)

## Opcodes

| Opcode    | Instruction          | Description                                                               |
| --------- | -------------------- | ------------------------------------------------------------------------- |
| `DE F8+i` | `FDIVP ST(i), ST(0)` | Divide ST(i) by ST(0), store result in ST(i), and pop the register stack. |
| `DE F9`   | `FDIVP`              | Divide ST(1) by ST(0), store result in ST(1), and pop the register stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Divide floating-point and pop". The entry says of the no-operand form:

> The no-operand version of the floating-point divide instructions always results in the register
> stack being popped. In some assemblers, the mnemonic for this instruction is FDIV rather than
> FDIVP.

With 2.0 loaded and then 8.0, the physical registers on the left with R7 on top, `fdivp`
(`fdivp st(1), st(0)`) divides ST(1) by ST(0), 2.0 / 8.0, and pops:

```
register  before fdivp          after fdivp
R7             2.0  ST(1)           0.25  ST(0)
R6             8.0  ST(0)          empty
TOP              6                     7
```

The result lands in R7, the register ST(1) named; the pop marks R6 empty and adds 1 to TOP, so R7
becomes ST(0).

## Related

- [`fdiv`](fdiv.md) -- the same division, leaving the register stack as it was.
- [`fdivrp`](fdivrp.md) -- divides the operands the other way around and pops.
- [`fmulp`](fmulp.md) -- multiplies and pops.
