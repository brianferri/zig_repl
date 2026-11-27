# `fucomip` -- **F**loating-Point **U**nordered **Com**pare, Set EFLAGS, and **P**op

[FCOMI/FCOMIP/FUCOMI/FUCOMIP -- Compare Floating-Point Values and Set EFLAGS](sdm/fcomi.md)

## Opcodes

| Opcode    | Instruction         | Description                                                                                               |
| --------- | ------------------- | --------------------------------------------------------------------------------------------------------- |
| `DF E8+i` | `FUCOMIP ST, ST(i)` | Compare ST(0) with ST(i), check for ordered values, set status flags accordingly, and pop register stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.3, lists it
as "Unordered compare floating-point, set EFLAGS, and pop"; the SDM doesn't spell out the I.

With 2.0 loaded and then a quiet NaN, `fucomip st, st(1)` compares ST(0) with ST(1) and pops:

```
register  before fucomip        after fucomip
R7             2.0  ST(1)            2.0  ST(0)
R6             NaN  ST(0)          empty
TOP              6                     7
ZF PF CF                           1 1 1
```

ZF, PF and CF all 1 is unordered, compared before the pop marked R6 empty.

## Related

- [`fucomi`](fucomi.md) -- compares and leaves the register stack as it is.
- [`fcomip`](fcomip.md) -- raises #IA for QNaNs too.
- [`fucomp`](fucomp.md) -- sets the FPU condition codes and pops.
