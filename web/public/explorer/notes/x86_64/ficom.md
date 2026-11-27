# `ficom` -- **I**nteger **Com**pare

[FICOM/FICOMP -- Compare Integer](sdm/ficom.md)

## Opcodes

| Opcode  | Instruction    | Description                |
| ------- | -------------- | -------------------------- |
| `DE /2` | `FICOM m16int` | Compare ST(0) with m16int. |
| `DA /2` | `FICOM m32int` | Compare ST(0) with m32int. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.3, lists it
as "Compare integer"; the SDM doesn't spell out the leading F.

For `ficom word ptr [m]` with ST(0) = 3.0 and the integer 3 in memory, the high byte of the status
word afterwards:

```
bit                 15  14  13  12  11  10   9   8
status word          B  C3  [  TOP   ]  C2  C1  C0
after ficom          0   1   1   1   1   0   0   0
```

The integer converts to 3.0, and C3, C2, C0 = 100 says the two are equal.

## Related

- [`ficomp`](ficomp.md) -- compares and pops.
- [`fcom`](fcom.md) -- compares with a floating-point operand, setting C0, C2 and C3 the same way.
