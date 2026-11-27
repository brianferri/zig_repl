# `setns` -- **Set** Byte if **N**ot **S**ign

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction  | Description                  |
| ------- | ------------ | ---------------------------- |
| `0F 99` | `SETNS r/m8` | Set byte if not sign (SF=0). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

For `cmp al, bl` with `al = 0x40` and `bl = 0x40`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0100 0000    0x40         64       64
bl              0100 0000    0x40         64       64
             ----------------------------------------
al - bl         0000 0000    0x00          0        0
true difference                            0        0

flag             CF   ZF   SF   OF   PF
after cmp         0    1    0    0    1
```

Here SF=0, so `setns cl` stores 1 in `cl`: bit 7 of the stored difference, 0x00, is 0.

## Related

- [`sets`](sets.md) -- the opposite condition.
- [`jns`](jns.md) -- jumps on the same condition.
- [`cmovns`](cmovns.md) -- moves on the same condition.
