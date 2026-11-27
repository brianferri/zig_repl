# `setpo` -- **Set** Byte if **P**arity **O**dd

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction  | Description                    |
| ------- | ------------ | ------------------------------ |
| `0F 9B` | `SETPO r/m8` | Set byte if parity odd (PF=0). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

For `cmp al, bl` with `al = 0x00` and `bl = 0x02`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0000    0x00          0        0
bl              0000 0010    0x02          2        2
             ----------------------------------------
al - bl         1111 1110    0xfe        254       -2
true difference                           -2       -2

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    0    0
```

Here PF=0, so `setpo cl` stores 1 in `cl`: the stored difference, 0xfe, has 7 bits set, an odd
count.

## Related

- [`setnp`](setnp.md) -- the same opcode, `0F 9B`.
- [`setpe`](setpe.md) -- the opposite condition.
- [`jpo`](jpo.md) -- jumps on the same condition.
- [`cmovpo`](cmovpo.md) -- moves on the same condition.
