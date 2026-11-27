# `setng` -- **Set** Byte if **N**ot **G**reater

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction  | Description                               |
| ------- | ------------ | ----------------------------------------- |
| `0F 9E` | `SETNG r/m8` | Set byte if not greater (ZF=1 or SF!= OF) |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the byte is 1 when
`a <= b` as signed numbers.

For `cmp al, bl` with `al = 0xff` and `bl = 0x01`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1111 1111    0xff        255       -1
bl              0000 0001    0x01          1        1
             ----------------------------------------
al - bl         1111 1110    0xfe        254       -2
true difference                          254       -2

flag             CF   ZF   SF   OF   PF
after cmp         0    0    1    0    0
```

Here SF=1 and OF=0 differ, so `setng cl` stores 1 in `cl`: as signed bytes, -1 <= 1. As unsigned
bytes the order is the other way: 255 > 1.

## Related

- [`setle`](setle.md) -- the same opcode, `0F 9E`.
- [`setnle`](setnle.md) -- the opposite condition.
- [`setna`](setna.md) -- the unsigned counterpart.
- [`jng`](jng.md) -- jumps on the same condition.
- [`cmovng`](cmovng.md) -- moves on the same condition.
