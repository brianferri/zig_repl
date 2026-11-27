# `sete` -- **Set** Byte if **E**qual

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction | Description               |
| ------- | ----------- | ------------------------- |
| `0F 94` | `SETE r/m8` | Set byte if equal (ZF=1). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

For `cmp al, bl` with `al = 0x00` and `bl = 0x00`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0000    0x00          0        0
bl              0000 0000    0x00          0        0
             ----------------------------------------
al - bl         0000 0000    0x00          0        0
true difference                            0        0

flag             CF   ZF   SF   OF   PF
after cmp         0    1    0    0    1
```

Here ZF=1, so `sete cl` stores 1 in `cl`: the two bytes are equal, so their difference is 0.

## Related

- [`setz`](setz.md) -- the same opcode, `0F 94`.
- [`setne`](setne.md) -- the opposite condition.
- [`je`](je.md) -- jumps on the same condition.
- [`cmove`](cmove.md) -- moves on the same condition.
