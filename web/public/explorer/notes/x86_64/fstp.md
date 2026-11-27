# `fstp` -- **F**loating-Point Value **St**ore and **P**op

[FST/FSTP -- Store Floating-Point Value](sdm/fst.md)

## Opcodes

| Opcode    | Instruction  | Description                                 |
| --------- | ------------ | ------------------------------------------- |
| `D9 /3`   | `FSTP m32fp` | Copy ST(0) to m32fp and pop register stack. |
| `DD /3`   | `FSTP m64fp` | Copy ST(0) to m64fp and pop register stack. |
| `DB /7`   | `FSTP m80fp` | Copy ST(0) to m80fp and pop register stack. |
| `DD D8+i` | `FSTP ST(i)` | Copy ST(0) to ST(i) and pop register stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.1, lists it
as "Store floating-point value and pop".

For `fstp qword ptr [m]` with 2.0 loaded and then 8.0, the physical registers on the left with R7 on
top:

```
register  before fstp           after fstp
R7             2.0  ST(1)            2.0  ST(0)
R6             8.0  ST(0)          empty
TOP              6                     7
m64fp                                8.0
```

The pop marks R6 empty and adds 1 to TOP, so 2.0 in R7 becomes ST(0) again.

## Related

- [`fst`](fst.md) -- stores and leaves the register stack as it is.
- [`fld`](fld.md) -- loads a floating-point value.
- [`fistp`](fistp.md) -- stores as an integer and pops.
- [`fbstp`](fbstp.md) -- stores as BCD and pops.
