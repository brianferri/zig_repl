# `fdivr` -- **F**loating-Point **Div**ide **R**everse

[FDIVR/FDIVRP/FIDIVR -- Reverse Divide](sdm/fdivr.md)

## Opcodes

| Opcode    | Instruction          | Description                                      |
| --------- | -------------------- | ------------------------------------------------ |
| `D8 /7`   | `FDIVR m32fp`        | Divide m32fp by ST(0) and store result in ST(0). |
| `DC /7`   | `FDIVR m64fp`        | Divide m64fp by ST(0) and store result in ST(0). |
| `D8 F8+i` | `FDIVR ST(0), ST(i)` | Divide ST(i) by ST(0) and store result in ST(0). |
| `DC F0+i` | `FDIVR ST(i), ST(0)` | Divide ST(0) by ST(i) and store result in ST(i). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Divide floating-point reverse". The entry explains the reversal:

> These instructions perform the reverse operations of the FDIV, FDIVP, and FIDIV instructions.
> They are provided to support more efficient coding.

With 2.0 loaded and then 8.0, the physical registers on the left with R7 on top,
`fdivr st(0), st(1)` divides ST(1) by ST(0), 2.0 / 8.0, and stores the quotient in ST(0):

```
register  before fdivr          after fdivr
R7             2.0  ST(1)            2.0  ST(1)
R6             8.0  ST(0)           0.25  ST(0)
TOP              6                     6
```

The result replaces ST(0) in R6; TOP stays at 6.

## Related

- [`fdiv`](fdiv.md) -- divides the destination by the source.
- [`fdivrp`](fdivrp.md) -- divides in reverse and pops.
- [`fidivr`](fidivr.md) -- divides an integer from memory by ST(0).
- [`fsubr`](fsubr.md) -- subtracts in reverse.
