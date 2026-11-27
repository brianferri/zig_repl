# `setnz` -- **Set** Byte if **N**ot **Z**ero

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction  | Description                  |
| ------- | ------------ | ---------------------------- |
| `0F 95` | `SETNZ r/m8` | Set byte if not zero (ZF=0). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

For `cmp al, bl` with `al = 0x30` and `bl = 0x03`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0011 0000    0x30         48       48
bl              0000 0011    0x03          3        3
             ----------------------------------------
al - bl         0010 1101    0x2d         45       45
true difference                           45       45

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    0    1
```

Here ZF=0, so `setnz cl` stores 1 in `cl`: the two bytes differ, so their difference isn't 0.

## Related

- [`setne`](setne.md) -- the same opcode, `0F 95`.
- [`setz`](setz.md) -- the opposite condition.
- [`jnz`](jnz.md) -- jumps on the same condition.
- [`cmovnz`](cmovnz.md) -- moves on the same condition.
