# `fxam` -- **F**loating-Point E**xam**ine

[FXAM -- Examine Floating-Point](sdm/fxam.md)

## Opcodes

| Opcode  | Instruction | Description                        |
| ------- | ----------- | ---------------------------------- |
| `D9 E5` | `FXAM`      | Classify value or number in ST(0). |

[Volume 1](https://cdrdv2-public.intel.com/929351/253665-093-sdm-vol-1.pdf), Section 5.2.3, lists it
as "Examine floating-point".

The entry's table of results:

| Class                | C3  | C2  | C0  |
| -------------------- | --- | --- | --- |
| Unsupported          | 0   | 0   | 0   |
| NaN                  | 0   | 0   | 1   |
| Normal finite number | 0   | 1   | 0   |
| Infinity             | 0   | 1   | 1   |
| Zero                 | 1   | 0   | 0   |
| Empty                | 1   | 0   | 1   |
| Denormal number      | 1   | 1   | 0   |

C1 receives the sign of ST(0).

For `fxam` with ST(0) = -1.5, the high byte of the status word afterwards:

```
bit                 15  14  13  12  11  10   9   8
status word          B  C3  [  TOP   ]  C2  C1  C0
after fxam           0   0   1   1   1   1   1   0
```

C3, C2, C0 = 010 is the class Normal, and C1 = 1 is the sign of -1.5.

## Related

- [`ftst`](ftst.md) -- compares ST(0) with 0.0.
- [`fnstsw`](fnstsw.md) -- copies the condition codes out to AX.
