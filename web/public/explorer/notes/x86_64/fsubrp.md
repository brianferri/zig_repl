# `fsubrp` -- **F**loating-Point **Sub**tract **R**everse and **P**op

[FSUBR/FSUBRP/FISUBR -- Reverse Subtract](sdm/fsubr.md)

## Opcodes

| Opcode    | Instruction           | Description                                                               |
| --------- | --------------------- | ------------------------------------------------------------------------- |
| `DE E0+i` | `FSUBRP ST(i), ST(0)` | Subtract ST(i) from ST(0), store result in ST(i), and pop register stack. |
| `DE E1`   | `FSUBRP`              | Subtract ST(1) from ST(0), store result in ST(1), and pop register stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Subtract floating-point reverse and pop".

With 2.0 loaded and then 8.0, the physical registers on the left with R7 on top, `fsubrp`
(`fsubrp st(1), st(0)`) subtracts ST(1) from ST(0), 8.0 - 2.0, stores the difference in ST(1) and
pops:

```
register  before fsubrp         after fsubrp
R7             2.0  ST(1)            6.0  ST(0)
R6             8.0  ST(0)          empty
TOP              6                     7
```

The result lands in R7, the register ST(1) named; the pop marks R6 empty and adds 1 to TOP, so R7
becomes ST(0).

## Related

- [`fsubp`](fsubp.md) -- subtracts in the usual order and pops.
- [`fsubr`](fsubr.md) -- subtracts in reverse and leaves the register stack as it is.
- [`fdivrp`](fdivrp.md) -- divides in reverse and pops.
