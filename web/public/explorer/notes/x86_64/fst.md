# `fst` -- **F**loating-Point Value **St**ore

[FST/FSTP -- Store Floating-Point Value](sdm/fst.md)

## Opcodes

| Opcode    | Instruction | Description          |
| --------- | ----------- | -------------------- |
| `D9 /2`   | `FST m32fp` | Copy ST(0) to m32fp. |
| `DD /2`   | `FST m64fp` | Copy ST(0) to m64fp. |
| `DD D0+i` | `FST ST(i)` | Copy ST(0) to ST(i). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.1, lists it
as "Store floating-point value".

A store to m32fp or m64fp rounds the significand to the destination's width by the RC field of the
FPU control word. Only FSTP has an m80fp form.

For `fst qword ptr [m]` with 2.0 loaded and then 8.0, the physical registers on the left with R7 on
top:

```
register  before fst            after fst
R7             2.0  ST(1)            2.0  ST(1)
R6             8.0  ST(0)            8.0  ST(0)
TOP              6                     6
m64fp                                8.0
```

The memory operand receives a copy of ST(0); the registers and TOP stay as they were.

## Related

- [`fstp`](fstp.md) -- stores and pops, and also stores m80fp.
- [`fld`](fld.md) -- loads a floating-point value.
- [`fist`](fist.md) -- stores as an integer.
