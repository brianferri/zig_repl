# `fdivrp` -- **F**loating-Point **Div**ide **R**everse and **P**op

[FDIVR/FDIVRP/FIDIVR -- Reverse Divide](sdm/fdivr.md)

## Opcodes

| Opcode    | Instruction           | Description                                                               |
| --------- | --------------------- | ------------------------------------------------------------------------- |
| `DE F0+i` | `FDIVRP ST(i), ST(0)` | Divide ST(0) by ST(i), store result in ST(i), and pop the register stack. |
| `DE F1`   | `FDIVRP`              | Divide ST(0) by ST(1), store result in ST(1), and pop the register stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Divide floating-point reverse and pop". The entry says of the no-operand form:

> The no-operand version of the floating-point divide instructions always results in the register
> stack being popped. In some assemblers, the mnemonic for this instruction is FDIVR rather than
> FDIVRP.

With 2.0 loaded and then 8.0, the physical registers on the left with R7 on top, `fdivrp`
(`fdivrp st(1), st(0)`) divides ST(0) by ST(1), 8.0 / 2.0, stores the quotient in ST(1) and pops:

```
register  before fdivrp         after fdivrp
R7             2.0  ST(1)            4.0  ST(0)
R6             8.0  ST(0)          empty
TOP              6                     7
```

The result lands in R7, the register ST(1) named; the pop marks R6 empty and adds 1 to TOP, so R7
becomes ST(0).

## Related

- [`fdivr`](fdivr.md) -- the same reverse division, leaving the register stack as it was.
- [`fdivp`](fdivp.md) -- divides the destination by the source and pops.
- [`fsubrp`](fsubrp.md) -- subtracts in reverse and pops.
