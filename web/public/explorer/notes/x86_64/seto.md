# `seto` -- **Set** Byte if **O**verflow

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction | Description                 |
| ------- | ----------- | --------------------------- |
| `0F 90` | `SETO r/m8` | Set byte if overflow (OF=1) |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

For `cmp al, bl` with `al = 0x90` and `bl = 0x70`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1001 0000    0x90        144     -112
bl              0111 0000    0x70        112      112
             ----------------------------------------
al - bl         0010 0000    0x20         32       32
true difference                           32     -224

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    1    0
```

Here OF=1, so `seto cl` stores 1 in `cl`: the true signed difference, -224, doesn't fit in a signed
byte.

## Related

- [`setno`](setno.md) -- the opposite condition.
- [`jo`](jo.md) -- jumps on the same condition.
- [`cmovo`](cmovo.md) -- moves on the same condition.
