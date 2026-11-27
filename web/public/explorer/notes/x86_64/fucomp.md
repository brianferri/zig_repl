# `fucomp` -- **F**loating-Point **U**nordered **Com**pare and **P**op

[FUCOM/FUCOMP/FUCOMPP -- Unordered Compare Floating-Point Values](sdm/fucom.md)

## Opcodes

| Opcode    | Instruction    | Description                                      |
| --------- | -------------- | ------------------------------------------------ |
| `DD E8+i` | `FUCOMP ST(i)` | Compare ST(0) with ST(i) and pop register stack. |
| `DD E9`   | `FUCOMP`       | Compare ST(0) with ST(1) and pop register stack. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.3, lists it
as "Unordered compare floating-point and pop".

With 8.0 loaded and then 2.0, the physical registers on the left with R7 on top, `fucomp st(1)`
compares ST(0) = 2.0 with ST(1) = 8.0 and pops:

```
register  before fucomp         after fucomp
R7             8.0  ST(1)            8.0  ST(0)
R6             2.0  ST(0)          empty
TOP              6                     7
C3 C2 C0                           0 0 1
```

C3, C2, C0 = 001 describes 2.0 < 8.0, compared before the pop marked R6 empty.

## Related

- [`fucom`](fucom.md) -- compares and leaves the register stack as it is.
- [`fucompp`](fucompp.md) -- compares and pops twice.
- [`fcomp`](fcomp.md) -- raises #IA for QNaNs too.
- [`fucomip`](fucomip.md) -- sets EFLAGS directly and pops.
