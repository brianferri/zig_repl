# `setz` -- **Set** Byte if **Z**ero

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction | Description              |
| ------- | ----------- | ------------------------ |
| `0F 94` | `SETZ r/m8` | Set byte if zero (ZF=1). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

For `cmp al, bl` with `al = 0x55` and `bl = 0x55`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0101 0101    0x55         85       85
bl              0101 0101    0x55         85       85
             ----------------------------------------
al - bl         0000 0000    0x00          0        0
true difference                            0        0

flag             CF   ZF   SF   OF   PF
after cmp         0    1    0    0    1
```

Here ZF=1, so `setz cl` stores 1 in `cl`: the two bytes are equal, so their difference is 0.

## Related

- [`sete`](sete.md) -- the same opcode, `0F 94`.
- [`setnz`](setnz.md) -- the opposite condition.
- [`jz`](jz.md) -- jumps on the same condition.
- [`cmovz`](cmovz.md) -- moves on the same condition.
