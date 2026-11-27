# `fcomip` -- **F**loating-Point **Com**pare, Set EFLAGS, and **P**op

[FCOMI/FCOMIP/FUCOMI/FUCOMIP -- Compare Floating-Point Values and Set EFLAGS](sdm/fcomi.md)

## Opcodes

| Opcode    | Instruction        | Description                                                                     |
| --------- | ------------------ | ------------------------------------------------------------------------------- |
| `DF F0+i` | `FCOMIP ST, ST(i)` | Compare ST(0) with ST(i), set status flags accordingly, and pop register stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.3, lists it
as "Compare floating-point, set EFLAGS, and pop"; the SDM doesn't spell out the I.

With 8.0 loaded and then 2.0, the physical registers on the left with R7 on top, `fcomip st, st(1)`
compares ST(0) = 2.0 with ST(1) = 8.0 and pops:

```
register  before fcomip         after fcomip
R7             8.0  ST(1)            8.0  ST(0)
R6             2.0  ST(0)          empty
TOP              6                     7
ZF PF CF                           0 0 1
```

CF = 1 describes 2.0 < 8.0, compared before the pop marked R6 empty.

## Related

- [`fcomi`](fcomi.md) -- the same comparison, leaving the register stack as it was.
- [`fucomip`](fucomip.md) -- raises #IA only for SNaNs and unsupported formats.
- [`fcomp`](fcomp.md) -- compares, sets the FPU condition codes, and pops.
