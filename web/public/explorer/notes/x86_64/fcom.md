# `fcom` -- **F**loating-Point **Com**pare

[FCOM/FCOMP/FCOMPP -- Compare Floating-Point Values](sdm/fcom.md)

## Opcodes

| Opcode    | Instruction  | Description               |
| --------- | ------------ | ------------------------- |
| `D8 /2`   | `FCOM m32fp` | Compare ST(0) with m32fp. |
| `DC /2`   | `FCOM m64fp` | Compare ST(0) with m64fp. |
| `D8 D0+i` | `FCOM ST(i)` | Compare ST(0) with ST(i). |
| `D8 D1`   | `FCOM`       | Compare ST(0) with ST(1). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.3, lists it
as "Compare floating-point".

The entry's table of results:

| Condition   | C3  | C2  | C0  |
| ----------- | --- | --- | --- |
| ST(0) > SRC | 0   | 0   | 0   |
| ST(0) < SRC | 0   | 0   | 1   |
| ST(0) = SRC | 1   | 0   | 0   |
| Unordered*  | 1   | 1   | 1   |

> * Flags not set if unmasked invalid-arithmetic-operand (#IA) exception is generated.

For `fcom st(1)` with ST(0) = 2.0 and ST(1) = 8.0, the high byte of the status word afterwards:

```
bit                 15  14  13  12  11  10   9   8
status word          B  C3  [  TOP   ]  C2  C1  C0
after fcom           0   0   1   1   0   0   0   1
```

C3, C2, C0 = 001 is the result for ST(0) < ST(1). TOP still reads 110B, 6: FCOM leaves the stack as
it is.

## Related

- [`fcomp`](fcomp.md), [`fcompp`](fcompp.md) -- compare and pop once or twice.
- [`fucom`](fucom.md) -- the unordered compare, which doesn't raise #IA for QNaNs.
- [`ficom`](ficom.md) -- compares with an integer from memory.
- [`fcomi`](fcomi.md) -- compares and sets EFLAGS.
- [`ftst`](ftst.md) -- compares with 0.0.
