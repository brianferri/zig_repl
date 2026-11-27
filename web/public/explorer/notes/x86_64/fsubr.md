# `fsubr` -- **F**loating-Point **Sub**tract **R**everse

[FSUBR/FSUBRP/FISUBR -- Reverse Subtract](sdm/fsubr.md)

## Opcodes

| Opcode    | Instruction          | Description                                          |
| --------- | -------------------- | ---------------------------------------------------- |
| `D8 /5`   | `FSUBR m32fp`        | Subtract ST(0) from m32fp and store result in ST(0). |
| `DC /5`   | `FSUBR m64fp`        | Subtract ST(0) from m64fp and store result in ST(0). |
| `D8 E8+i` | `FSUBR ST(0), ST(i)` | Subtract ST(0) from ST(i) and store result in ST(0). |
| `DC E0+i` | `FSUBR ST(i), ST(0)` | Subtract ST(i) from ST(0) and store result in ST(i). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.2, lists it
as "Subtract floating-point reverse".

With 2.0 loaded and then 8.0, the physical registers on the left with R7 on top,
`fsubr st(0), st(1)` subtracts ST(0) from ST(1), 2.0 - 8.0, and stores the difference in ST(0):

```
register  before fsubr          after fsubr
R7             2.0  ST(1)            2.0  ST(1)
R6             8.0  ST(0)           -6.0  ST(0)
TOP              6                     6
```

The result replaces ST(0) in R6; TOP stays at 6.

## Related

- [`fsub`](fsub.md) -- subtracts in the usual order.
- [`fsubrp`](fsubrp.md) -- subtracts in reverse and pops.
- [`fisubr`](fisubr.md) -- subtracts from an integer in memory.
- [`fdivr`](fdivr.md) -- divides in reverse.
