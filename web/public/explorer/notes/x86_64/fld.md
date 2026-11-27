# `fld` -- **F**loating-Point Value **L**oa**d**

[FLD -- Load Floating-Point Value](sdm/fld.md)

## Opcodes

| Opcode    | Instruction | Description                             |
| --------- | ----------- | --------------------------------------- |
| `D9 /0`   | `FLD m32fp` | Push m32fp onto the FPU register stack. |
| `DD /0`   | `FLD m64fp` | Push m64fp onto the FPU register stack. |
| `DB /5`   | `FLD m80fp` | Push m80fp onto the FPU register stack. |
| `D9 C0+i` | `FLD ST(i)` | Push ST(i) onto the FPU register stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.1, lists it
as "Load floating-point value".

Loading 8.0 from memory when 2.0 is already in R7, the physical registers on the left with R7 on top
and ST(i) counting from TOP:

```
register  before fld            after fld
R7             2.0  ST(0)            2.0  ST(1)
R6           empty                   8.0  ST(0)
TOP              7                     6
```

TOP drops from 7 to 6 and the value lands in R6, so the old ST(0) becomes ST(1).

## Related

- [`fst`](fst.md), [`fstp`](fstp.md) -- store ST(0) back to memory or a register.
- [`fild`](fild.md) -- loads an integer.
- [`fbld`](fbld.md) -- loads a BCD value.
- [`fld1`](fld1.md), [`fldz`](fldz.md), [`fldpi`](fldpi.md) -- push a constant.
- [`fxch`](fxch.md) -- exchanges ST(0) with another register.
