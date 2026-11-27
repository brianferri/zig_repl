# `dec` -- **Dec**rement by 1

[DEC -- Decrement by 1](sdm/dec.md)

## Opcodes

| Opcode          | Instruction | Description           |
| --------------- | ----------- | --------------------- |
| `FE /1`         | `DEC r/m8`  | Decrement r/m8 by 1.  |
| `FF /1`         | `DEC r/m16` | Decrement r/m16 by 1. |
| `FF /1`         | `DEC r/m32` | Decrement r/m32 by 1. |
| `REX.W + FF /1` | `DEC r/m64` | Decrement r/m64 by 1. |
| `48+rw`         | `DEC r16`   | Decrement r16 by 1.   |
| `48+rd`         | `DEC r32`   | Decrement r32 by 1.   |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The 8-bit form carries that note in the SDM. The last two forms aren't encodable in 64-bit mode,
where 48H through 4FH are REX prefixes.

Starting each time from `al = 0x00` and CF=0, `sub al, 1` and `dec al` store the same byte:

```
                    al    CF   ZF   SF   OF
before            0x00     0
sub al, 1         0xff     1    0    1    0
dec al            0xff     0    0    1    0
```

Both wrap to 0xff and set SF. Only SUB writes the borrow into CF; DEC leaves CF at 0, the value it
had.

## Related

- [`inc`](inc.md) -- adds 1.
- [`sub`](sub.md) -- subtracts and updates CF.
- [`loop`](loop.md) -- decrements a counter and jumps.
