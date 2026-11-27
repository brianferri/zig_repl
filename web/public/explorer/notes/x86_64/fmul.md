# `fmul` -- **F**loating-Point **Mul**tiply

[FMUL/FMULP/FIMUL -- Multiply](sdm/fmul.md)

## Opcodes

| Opcode    | Instruction         | Description                                        |
| --------- | ------------------- | -------------------------------------------------- |
| `D8 /1`   | `FMUL m32fp`        | Multiply ST(0) by m32fp and store result in ST(0). |
| `DC /1`   | `FMUL m64fp`        | Multiply ST(0) by m64fp and store result in ST(0). |
| `D8 C8+i` | `FMUL ST(0), ST(i)` | Multiply ST(0) by ST(i) and store result in ST(0). |
| `DC C8+i` | `FMUL ST(i), ST(0)` | Multiply ST(i) by ST(0) and store result in ST(i). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Multiply floating-point".

With 2.0 loaded and then 8.0, the physical registers on the left with R7 on top, `fmul st(0), st(1)`
multiplies ST(0) by ST(1), 8.0 x 2.0:

```
register  before fmul           after fmul
R7             2.0  ST(1)            2.0  ST(1)
R6             8.0  ST(0)           16.0  ST(0)
TOP              6                     6
```

The result replaces ST(0) in R6; TOP stays at 6.

## Related

- [`fmulp`](fmulp.md) -- multiplies and pops the register stack.
- [`fimul`](fimul.md) -- multiplies by an integer from memory.
- [`fdiv`](fdiv.md) -- divides.
- [`fadd`](fadd.md) -- adds.
