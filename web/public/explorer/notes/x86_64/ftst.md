# `ftst` -- **F**loating-Point **T**e**st**

[FTST -- TEST](sdm/ftst.md)

## Opcodes

| Opcode  | Instruction | Description             |
| ------- | ----------- | ----------------------- |
| `D9 E4` | `FTST`      | Compare ST(0) with 0.0. |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.3, lists it
as "Test floating-point (compare with 0.0)".

The entry's table of results:

| Condition   | C3  | C2  | C0  |
| ----------- | --- | --- | --- |
| ST(0) > 0.0 | 0   | 0   | 0   |
| ST(0) < 0.0 | 0   | 0   | 1   |
| ST(0) = 0.0 | 1   | 0   | 0   |
| Unordered   | 1   | 1   | 1   |

For `ftst` with ST(0) = -0.0, the high byte of the status word afterwards:

```
bit                 15  14  13  12  11  10   9   8
status word          B  C3  [  TOP   ]  C2  C1  C0
after ftst           0   1   1   1   1   0   0   0
```

C3, C2, C0 = 100 says ST(0) = 0.0: the sign of a zero doesn't take part in the compare.

## Related

- [`fcom`](fcom.md) -- compares with another value.
- [`fxam`](fxam.md) -- classifies ST(0).
- [`fldz`](fldz.md) -- pushes +0.0.
- [`fnstsw`](fnstsw.md) -- copies the condition codes out to AX.
