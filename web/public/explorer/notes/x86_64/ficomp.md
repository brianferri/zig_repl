# `ficomp` -- **I**nteger **Com**pare and **P**op

[FICOM/FICOMP -- Compare Integer](sdm/ficom.md)

## Opcodes

| Opcode  | Instruction     | Description                                       |
| ------- | --------------- | ------------------------------------------------- |
| `DE /3` | `FICOMP m16int` | Compare ST(0) with m16int and pop stack register. |
| `DA /3` | `FICOMP m32int` | Compare ST(0) with m32int and pop stack register. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.3, lists it
as "Compare integer and pop"; the SDM doesn't spell out the leading F.

With 2.0 loaded and then 3.0, `ficomp word ptr [m]` compares ST(0) with the integer 3 in memory and
pops:

```
register  before ficomp         after ficomp
R7             2.0  ST(1)            2.0  ST(0)
R6             3.0  ST(0)          empty
TOP              6                     7
C3 C2 C0                           1 0 0
```

C3, C2, C0 = 100 says 3.0 equals the converted integer.

## Related

- [`ficom`](ficom.md) -- the same comparison, leaving the register stack as it was.
- [`fcomp`](fcomp.md) -- compares with a floating-point operand and pops.
