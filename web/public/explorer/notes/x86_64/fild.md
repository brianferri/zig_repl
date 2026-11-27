# `fild` -- **I**nteger **L**oa**d**

[FILD -- Load Integer](sdm/fild.md)

## Opcodes

| Opcode  | Instruction   | Description                              |
| ------- | ------------- | ---------------------------------------- |
| `DF /0` | `FILD m16int` | Push m16int onto the FPU register stack. |
| `DB /0` | `FILD m32int` | Push m32int onto the FPU register stack. |
| `DF /5` | `FILD m64int` | Push m64int onto the FPU register stack. |

The SDM doesn't spell out the leading F.

For `fild dword ptr [m]` with the integer -3 in memory and 2.0 already in R7, the physical registers
on the left with R7 on top:

```
register  before fild           after fild
R7             2.0  ST(0)            2.0  ST(1)
R6           empty                  -3.0  ST(0)
TOP              7                     6
m32int          -3                    -3
```

The integer arrives in R6 converted to double extended-precision floating point.

## Related

- [`fist`](fist.md), [`fistp`](fistp.md) -- store ST(0) as an integer.
- [`fld`](fld.md) -- loads a floating-point value.
- [`fbld`](fbld.md) -- loads a BCD value.
