# `setb` -- **Set** Byte if **B**elow

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction | Description               |
| ------- | ----------- | ------------------------- |
| `0F 92` | `SETB r/m8` | Set byte if below (CF=1). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the byte is 1 when
`a < b` as unsigned numbers.

For `cmp al, bl` with `al = 0x10` and `bl = 0x80`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0001 0000    0x10         16       16
bl              1000 0000    0x80        128     -128
             ----------------------------------------
al - bl         1001 0000    0x90        144     -112
true difference                         -112      144

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    1    1
```

Here CF=1, so `setb cl` stores 1 in `cl`: as unsigned bytes, 16 < 128, so the subtraction borrows.
As signed bytes the order is the other way: 16 > -128.

## Related

- [`setnae`](setnae.md), [`setc`](setc.md) -- the same opcode, `0F 92`.
- [`setae`](setae.md) -- the opposite condition.
- [`setl`](setl.md) -- the signed counterpart.
- [`jb`](jb.md) -- jumps on the same condition.
- [`cmovb`](cmovb.md) -- moves on the same condition.
