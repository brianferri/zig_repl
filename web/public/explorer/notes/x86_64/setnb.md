# `setnb` -- **Set** Byte if **N**ot **B**elow

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction  | Description                   |
| ------- | ------------ | ----------------------------- |
| `0F 93` | `SETNB r/m8` | Set byte if not below (CF=0). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the byte is 1 when
`a >= b` as unsigned numbers.

For `cmp al, bl` with `al = 0xff` and `bl = 0x00`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1111 1111    0xff        255       -1
bl              0000 0000    0x00          0        0
             ----------------------------------------
al - bl         1111 1111    0xff        255       -1
true difference                          255       -1

flag             CF   ZF   SF   OF   PF
after cmp         0    0    1    0    1
```

Here CF=0, so `setnb cl` stores 1 in `cl`: as unsigned bytes, 255 >= 0, so the subtraction doesn't
borrow. As signed bytes the order is the other way: -1 < 0.

## Related

- [`setae`](setae.md), [`setnc`](setnc.md) -- the same opcode, `0F 93`.
- [`setb`](setb.md) -- the opposite condition.
- [`setnl`](setnl.md) -- the signed counterpart.
- [`jnb`](jnb.md) -- jumps on the same condition.
- [`cmovnb`](cmovnb.md) -- moves on the same condition.
