# `fcompp` -- **F**loating-Point **Com**pare and **P**op, **P**op

[FCOM/FCOMP/FCOMPP -- Compare Floating-Point Values](sdm/fcom.md)

## Opcodes

| Opcode  | Instruction | Description                                            |
| ------- | ----------- | ------------------------------------------------------ |
| `DE D9` | `FCOMPP`    | Compare ST(0) with ST(1) and pop register stack twice. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.3, lists it
as "Compare floating-point and pop twice"; the doubled P is the second pop.

With 8.0 loaded and then 2.0, the physical registers on the left with R7 on top, `fcompp` compares
ST(0) = 2.0 with ST(1) = 8.0 and pops twice:

```
register  before fcompp         after fcompp
R7             8.0  ST(1)          empty
R6             2.0  ST(0)          empty
TOP              6                     0
C3 C2 C0                           0 0 1
```

The two pops take TOP from 6 to 7 and then around to 0, and leave both registers empty.

## Related

- [`fcomp`](fcomp.md) -- compares and pops once.
- [`fucompp`](fucompp.md) -- the unordered compare that pops twice.
