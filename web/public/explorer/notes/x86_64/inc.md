# `inc` -- **Inc**rement by 1

[INC -- Increment by 1](sdm/inc.md)

## Opcodes

| Opcode          | Instruction | Description                         |
| --------------- | ----------- | ----------------------------------- |
| `FE /0`         | `INC r/m8`  | Increment r/m byte by 1.            |
| `FF /0`         | `INC r/m16` | Increment r/m word by 1.            |
| `FF /0`         | `INC r/m32` | Increment r/m doubleword by 1.      |
| `REX.W + FF /0` | `INC r/m64` | Increment r/m quadword by 1.        |
| `40+ rw`        | `INC r16`   | Increment word register by 1.       |
| `40+ rd`        | `INC r32`   | Increment doubleword register by 1. |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

> 40H through 47H are REX prefixes in 64-bit mode.

The 8-bit form carries the first note in the SDM, the register forms the second.

Starting each time from `al = 0xff` and CF=0, `add al, 1` and `inc al` store the same byte:

```
                    al    CF   ZF   SF   OF
before            0xff     0
add al, 1         0x00     1    1    0    0
inc al            0x00     0    1    0    0
```

Both wrap to 0 and set ZF. Only ADD writes the carry out of bit 7 into CF; INC leaves CF at 0, the
value it had.

## Related

- [`dec`](dec.md) -- subtracts 1.
- [`add`](add.md) -- adds and updates CF.
- [`xadd`](xadd.md) -- exchanges and adds.
