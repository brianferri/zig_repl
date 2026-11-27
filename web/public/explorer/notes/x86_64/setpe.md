# `setpe` -- **Set** Byte if **P**arity **E**ven

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction  | Description                     |
| ------- | ------------ | ------------------------------- |
| `0F 9A` | `SETPE r/m8` | Set byte if parity even (PF=1). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

For `cmp al, bl` with `al = 0x99` and `bl = 0x00`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1001 1001    0x99        153     -103
bl              0000 0000    0x00          0        0
             ----------------------------------------
al - bl         1001 1001    0x99        153     -103
true difference                          153     -103

flag             CF   ZF   SF   OF   PF
after cmp         0    0    1    0    1
```

Here PF=1, so `setpe cl` stores 1 in `cl`: the stored difference, 0x99, has 4 bits set, an even
count.

## Related

- [`setp`](setp.md) -- the same opcode, `0F 9A`.
- [`setpo`](setpo.md) -- the opposite condition.
- [`jpe`](jpe.md) -- jumps on the same condition.
- [`cmovpe`](cmovpe.md) -- moves on the same condition.
