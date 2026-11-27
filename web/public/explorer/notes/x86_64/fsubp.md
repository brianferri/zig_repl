# `fsubp` -- **F**loating-Point **Sub**tract and **P**op

[FSUB/FSUBP/FISUB -- Subtract](sdm/fsub.md)

## Opcodes

| Opcode    | Instruction          | Description                                                               |
| --------- | -------------------- | ------------------------------------------------------------------------- |
| `DE E8+i` | `FSUBP ST(i), ST(0)` | Subtract ST(0) from ST(i), store result in ST(i), and pop register stack. |
| `DE E9`   | `FSUBP`              | Subtract ST(0) from ST(1), store result in ST(1), and pop register stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Subtract floating-point and pop".

With 2.0 loaded and then 8.0, the physical registers on the left with R7 on top, `fsubp`
(`fsubp st(1), st(0)`) subtracts ST(0) from ST(1), 2.0 - 8.0, and pops:

```
register  before fsubp          after fsubp
R7             2.0  ST(1)           -6.0  ST(0)
R6             8.0  ST(0)          empty
TOP              6                     7
```

The result lands in R7, the register ST(1) named; the pop marks R6 empty and adds 1 to TOP, so R7
becomes ST(0).

## Related

- [`fsubrp`](fsubrp.md) -- subtracts with the operands reversed and pops.
- [`fsub`](fsub.md) -- subtracts and leaves the register stack as it is.
- [`faddp`](faddp.md) -- adds and pops.
