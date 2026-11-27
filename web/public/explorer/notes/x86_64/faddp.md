# `faddp` -- **F**loating-Point **Add** and **P**op

[FADD/FADDP/FIADD -- Add](sdm/fadd.md)

## Opcodes

| Opcode    | Instruction          | Description                                                            |
| --------- | -------------------- | ---------------------------------------------------------------------- |
| `DE C0+i` | `FADDP ST(i), ST(0)` | Add ST(0) to ST(i), store result in ST(i), and pop the register stack. |
| `DE C1`   | `FADDP`              | Add ST(0) to ST(1), store result in ST(1), and pop the register stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Add floating-point and pop". The entry says of the no-operand form:

> (The no-operand version of the floating-point add instructions always results in the register
> stack being popped. In some assemblers, the mnemonic for this instruction is FADD rather than
> FADDP.)

With 2.0 loaded and then 8.0, the physical registers on the left with R7 on top, `faddp`
(`faddp st(1), st(0)`) adds ST(0) to ST(1), 2.0 + 8.0, and pops:

```
register  before faddp          after faddp
R7             2.0  ST(1)           10.0  ST(0)
R6             8.0  ST(0)          empty
TOP              6                     7
```

The result lands in R7, the register ST(1) named; the pop marks R6 empty and adds 1 to TOP, so R7
becomes ST(0).

## Related

- [`fadd`](fadd.md) -- the same addition, leaving the register stack as it was.
- [`fiadd`](fiadd.md) -- adds an integer from memory.
- [`fsubp`](fsubp.md) -- subtracts and pops.
