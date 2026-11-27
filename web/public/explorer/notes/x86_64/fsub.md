# `fsub` -- **F**loating-Point **Sub**tract

[FSUB/FSUBP/FISUB -- Subtract](sdm/fsub.md)

## Opcodes

| Opcode    | Instruction         | Description                                          |
| --------- | ------------------- | ---------------------------------------------------- |
| `D8 /4`   | `FSUB m32fp`        | Subtract m32fp from ST(0) and store result in ST(0). |
| `DC /4`   | `FSUB m64fp`        | Subtract m64fp from ST(0) and store result in ST(0). |
| `D8 E0+i` | `FSUB ST(0), ST(i)` | Subtract ST(i) from ST(0) and store result in ST(0). |
| `DC E8+i` | `FSUB ST(i), ST(0)` | Subtract ST(0) from ST(i) and store result in ST(i). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Subtract floating-point".

With 2.0 loaded and then 8.0, the physical registers on the left with R7 on top, `fsub st(0), st(1)`
subtracts ST(1) from ST(0), 8.0 - 2.0:

```
register  before fsub           after fsub
R7             2.0  ST(1)            2.0  ST(1)
R6             8.0  ST(0)            6.0  ST(0)
TOP              6                     6
```

The result replaces ST(0) in R6; TOP stays at 6.

## Related

- [`fsubr`](fsubr.md) -- subtracts with the operands reversed.
- [`fsubp`](fsubp.md) -- subtracts and pops the register stack.
- [`fisub`](fisub.md) -- subtracts an integer from memory.
- [`fadd`](fadd.md) -- adds.
