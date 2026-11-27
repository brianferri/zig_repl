# `fadd` -- **F**loating-Point **Add**

[FADD/FADDP/FIADD -- Add](sdm/fadd.md)

## Opcodes

| Opcode    | Instruction         | Description                                   |
| --------- | ------------------- | --------------------------------------------- |
| `D8 /0`   | `FADD m32fp`        | Add m32fp to ST(0) and store result in ST(0). |
| `DC /0`   | `FADD m64fp`        | Add m64fp to ST(0) and store result in ST(0). |
| `D8 C0+i` | `FADD ST(0), ST(i)` | Add ST(0) to ST(i) and store result in ST(0). |
| `DC C0+i` | `FADD ST(i), ST(0)` | Add ST(i) to ST(0) and store result in ST(i). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Add floating-point".

With 2.0 loaded and then 8.0, the physical registers on the left with R7 on top, `fadd st(0), st(1)`
adds ST(1) to ST(0), 8.0 + 2.0:

```
register  before fadd           after fadd
R7             2.0  ST(1)            2.0  ST(1)
R6             8.0  ST(0)           10.0  ST(0)
TOP              6                     6
```

The result replaces ST(0) in R6; TOP stays at 6.

## Related

- [`faddp`](faddp.md) -- adds and pops the register stack.
- [`fiadd`](fiadd.md) -- adds an integer from memory.
- [`fsub`](fsub.md) -- subtracts.
