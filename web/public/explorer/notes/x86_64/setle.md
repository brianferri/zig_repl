# `setle` -- **Set** Byte if **L**ess or **E**qual

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction  | Description                                  |
| ------- | ------------ | -------------------------------------------- |
| `0F 9E` | `SETLE r/m8` | Set byte if less or equal (ZF=1 or SF!= OF). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the byte is 1 when
`a <= b` as signed numbers.

For `cmp al, bl` with `al = 0x80` and `bl = 0x7f`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1000 0000    0x80        128     -128
bl              0111 1111    0x7f        127      127
             ----------------------------------------
al - bl         0000 0001    0x01          1        1
true difference                            1     -255

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    1    0
```

Here SF=0 and OF=1 differ, so `setle cl` stores 1 in `cl`: as signed bytes, -128 <= 127; the true
difference, -255, doesn't fit in a signed byte, which flips the stored sign bit and sets OF.

## Related

- [`setng`](setng.md) -- the same opcode, `0F 9E`.
- [`setg`](setg.md) -- the opposite condition.
- [`setbe`](setbe.md) -- the unsigned counterpart.
- [`jle`](jle.md) -- jumps on the same condition.
- [`cmovle`](cmovle.md) -- moves on the same condition.
