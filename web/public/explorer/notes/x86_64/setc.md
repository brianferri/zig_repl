# `setc` -- **Set** Byte if **C**arry

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction | Description               |
| ------- | ----------- | ------------------------- |
| `0F 92` | `SETC r/m8` | Set byte if carry (CF=1). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

For `cmp al, bl` with `al = 0x40` and `bl = 0xc0`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0100 0000    0x40         64       64
bl              1100 0000    0xc0        192      -64
             ----------------------------------------
al - bl         1000 0000    0x80        128     -128
true difference                         -128      128

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    1    0
```

Here CF=1, so `setc cl` stores 1 in `cl`: as unsigned bytes, 64 < 192, so the subtraction borrows.
As signed bytes the order is the other way: 64 > -64.

## Related

- [`setb`](setb.md), [`setnae`](setnae.md) -- the same opcode, `0F 92`.
- [`setnc`](setnc.md) -- the opposite condition.
- [`jc`](jc.md) -- jumps on the same condition.
- [`cmovc`](cmovc.md) -- moves on the same condition.
