# `setnae` -- **Set** Byte if **N**ot **A**bove or **E**qual

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction   | Description                            |
| ------- | ------------- | -------------------------------------- |
| `0F 92` | `SETNAE r/m8` | Set byte if not above or equal (CF=1). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the byte is 1 when
`a < b` as unsigned numbers.

For `cmp al, bl` with `al = 0x64` and `bl = 0xc8`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0110 0100    0x64        100      100
bl              1100 1000    0xc8        200      -56
             ----------------------------------------
al - bl         1001 1100    0x9c        156     -100
true difference                         -100      156

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    1    1
```

Here CF=1, so `setnae cl` stores 1 in `cl`: as unsigned bytes, 100 < 200, so the subtraction
borrows. As signed bytes the order is the other way: 100 > -56.

## Related

- [`setb`](setb.md), [`setc`](setc.md) -- the same opcode, `0F 92`.
- [`setae`](setae.md) -- the opposite condition.
- [`setnge`](setnge.md) -- the signed counterpart.
- [`jnae`](jnae.md) -- jumps on the same condition.
- [`cmovnae`](cmovnae.md) -- moves on the same condition.
