# `setnc` -- **Set** Byte if **N**ot **C**arry

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction  | Description                   |
| ------- | ------------ | ----------------------------- |
| `0F 93` | `SETNC r/m8` | Set byte if not carry (CF=0). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

For `cmp al, bl` with `al = 0x0a` and `bl = 0x09`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 1010    0x0a         10       10
bl              0000 1001    0x09          9        9
             ----------------------------------------
al - bl         0000 0001    0x01          1        1
true difference                            1        1

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    0    0
```

Here CF=0, so `setnc cl` stores 1 in `cl`: as unsigned bytes, 10 >= 9, so the subtraction doesn't
borrow.

## Related

- [`setae`](setae.md), [`setnb`](setnb.md) -- the same opcode, `0F 93`.
- [`setc`](setc.md) -- the opposite condition.
- [`jnc`](jnc.md) -- jumps on the same condition.
- [`cmovnc`](cmovnc.md) -- moves on the same condition.
