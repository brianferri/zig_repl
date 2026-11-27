# `setp` -- **Set** Byte if **P**arity

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction | Description                |
| ------- | ----------- | -------------------------- |
| `0F 9A` | `SETP r/m8` | Set byte if parity (PF=1). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

For `cmp al, bl` with `al = 0x10` and `bl = 0x10`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0001 0000    0x10         16       16
bl              0001 0000    0x10         16       16
             ----------------------------------------
al - bl         0000 0000    0x00          0        0
true difference                            0        0

flag             CF   ZF   SF   OF   PF
after cmp         0    1    0    0    1
```

Here PF=1, so `setp cl` stores 1 in `cl`: the stored difference, 0x00, has 0 bits set, an even
count.

## Related

- [`setpe`](setpe.md) -- the same opcode, `0F 9A`.
- [`setnp`](setnp.md) -- the opposite condition.
- [`jp`](jp.md) -- jumps on the same condition.
- [`cmovp`](cmovp.md) -- moves on the same condition.
