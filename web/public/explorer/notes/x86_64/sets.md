# `sets` -- **Set** Byte if **S**ign

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction | Description              |
| ------- | ----------- | ------------------------ |
| `0F 98` | `SETS r/m8` | Set byte if sign (SF=1). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

For `cmp al, bl` with `al = 0x7f` and `bl = 0xff`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0111 1111    0x7f        127      127
bl              1111 1111    0xff        255       -1
             ----------------------------------------
al - bl         1000 0000    0x80        128     -128
true difference                         -128      128

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    1    0
```

Here SF=1, so `sets cl` stores 1 in `cl`: bit 7 of the stored difference, 0x80, is 1; the true
difference, 128, doesn't fit in a signed byte, so SF differs from its sign.

## Related

- [`setns`](setns.md) -- the opposite condition.
- [`js`](js.md) -- jumps on the same condition.
- [`cmovs`](cmovs.md) -- moves on the same condition.
