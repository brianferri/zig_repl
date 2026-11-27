# `fdiv` -- **F**loating-Point **Div**ide

[FDIV/FDIVP/FIDIV -- Divide](sdm/fdiv.md)

## Opcodes

| Opcode    | Instruction         | Description                                      |
| --------- | ------------------- | ------------------------------------------------ |
| `D8 /6`   | `FDIV m32fp`        | Divide ST(0) by m32fp and store result in ST(0). |
| `DC /6`   | `FDIV m64fp`        | Divide ST(0) by m64fp and store result in ST(0). |
| `D8 F0+i` | `FDIV ST(0), ST(i)` | Divide ST(0) by ST(i) and store result in ST(0). |
| `DC F8+i` | `FDIV ST(i), ST(0)` | Divide ST(i) by ST(0) and store result in ST(i). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Divide floating-point".

With 2.0 loaded and then 8.0, the physical registers on the left with R7 on top, `fdiv st(0), st(1)`
divides ST(0) by ST(1), 8.0 / 2.0:

```
register  before fdiv           after fdiv
R7             2.0  ST(1)            2.0  ST(1)
R6             8.0  ST(0)            4.0  ST(0)
TOP              6                     6
```

The result replaces ST(0) in R6; TOP stays at 6.

## Related

- [`fdivp`](fdivp.md) -- divides and pops the register stack.
- [`fdivr`](fdivr.md) -- divides the operands the other way around.
- [`fidiv`](fidiv.md) -- divides by an integer from memory.
- [`fmul`](fmul.md) -- multiplies.
