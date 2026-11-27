# `fmulp` -- **F**loating-Point **Mul**tiply and **P**op

[FMUL/FMULP/FIMUL -- Multiply](sdm/fmul.md)

## Opcodes

| Opcode    | Instruction          | Description                                                                 |
| --------- | -------------------- | --------------------------------------------------------------------------- |
| `DE C8+i` | `FMULP ST(i), ST(0)` | Multiply ST(i) by ST(0), store result in ST(i), and pop the register stack. |
| `DE C9`   | `FMULP`              | Multiply ST(1) by ST(0), store result in ST(1), and pop the register stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Multiply floating-point and pop".

With 2.0 loaded and then 8.0, the physical registers on the left with R7 on top, `fmulp`
(`fmulp st(1), st(0)`) multiplies ST(1) by ST(0), 2.0 x 8.0, and pops:

```
register  before fmulp          after fmulp
R7             2.0  ST(1)           16.0  ST(0)
R6             8.0  ST(0)          empty
TOP              6                     7
```

The result lands in R7, the register ST(1) named; the pop marks R6 empty and adds 1 to TOP, so R7
becomes ST(0).

## Related

- [`fmul`](fmul.md) -- multiplies and leaves the register stack as it is.
- [`fimul`](fimul.md) -- multiplies by an integer from memory.
- [`fdivp`](fdivp.md) -- divides and pops.
- [`faddp`](faddp.md) -- adds and pops.
