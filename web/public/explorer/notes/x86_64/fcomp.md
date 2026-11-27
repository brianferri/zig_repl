# `fcomp` -- **F**loating-Point **Com**pare and **P**op

[FCOM/FCOMP/FCOMPP -- Compare Floating-Point Values](sdm/fcom.md)

## Opcodes

| Opcode    | Instruction   | Description                                      |
| --------- | ------------- | ------------------------------------------------ |
| `D8 /3`   | `FCOMP m32fp` | Compare ST(0) with m32fp and pop register stack. |
| `DC /3`   | `FCOMP m64fp` | Compare ST(0) with m64fp and pop register stack. |
| `D8 D8+i` | `FCOMP ST(i)` | Compare ST(0) with ST(i) and pop register stack. |
| `D8 D9`   | `FCOMP`       | Compare ST(0) with ST(1) and pop register stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.3, lists it
as "Compare floating-point and pop".

With 8.0 loaded and then 2.0, the physical registers on the left with R7 on top, `fcomp st(1)`
compares ST(0) = 2.0 with ST(1) = 8.0 and pops:

```
register  before fcomp          after fcomp
R7             8.0  ST(1)            8.0  ST(0)
R6             2.0  ST(0)          empty
TOP              6                     7
C3 C2 C0                           0 0 1
```

C3, C2, C0 = 001 describes 2.0 < 8.0, compared before the pop marked R6 empty.

## Related

- [`fcom`](fcom.md) -- the same comparison, leaving the register stack as it was.
- [`fcompp`](fcompp.md) -- compares and pops twice.
- [`fucomp`](fucomp.md) -- the unordered compare and pop.
- [`ficomp`](ficomp.md) -- compares with an integer from memory and pops.
