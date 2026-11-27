# `setae` -- **Set** Byte if **A**bove or **E**qual

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction  | Description                        |
| ------- | ------------ | ---------------------------------- |
| `0F 93` | `SETAE r/m8` | Set byte if above or equal (CF=0). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the byte is 1 when
`a >= b` as unsigned numbers.

For `cmp al, bl` with `al = 0x42` and `bl = 0x42`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0100 0010    0x42         66       66
bl              0100 0010    0x42         66       66
             ----------------------------------------
al - bl         0000 0000    0x00          0        0
true difference                            0        0

flag             CF   ZF   SF   OF   PF
after cmp         0    1    0    0    1
```

Here CF=0, so `setae cl` stores 1 in `cl`: as unsigned bytes, 66 >= 66, so the subtraction doesn't
borrow.

## Related

- [`setnb`](setnb.md), [`setnc`](setnc.md) -- the same opcode, `0F 93`.
- [`setb`](setb.md) -- the opposite condition.
- [`setge`](setge.md) -- the signed counterpart.
- [`jae`](jae.md) -- jumps on the same condition.
- [`cmovae`](cmovae.md) -- moves on the same condition.
