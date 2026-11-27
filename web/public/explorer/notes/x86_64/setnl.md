# `setnl` -- **Set** Byte if **N**ot **L**ess

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction  | Description                   |
| ------- | ------------ | ----------------------------- |
| `0F 9D` | `SETNL r/m8` | Set byte if not less (SF=OF). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the byte is 1 when
`a >= b` as signed numbers.

For `cmp al, bl` with `al = 0x00` and `bl = 0xff`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0000    0x00          0        0
bl              1111 1111    0xff        255       -1
             ----------------------------------------
al - bl         0000 0001    0x01          1        1
true difference                         -255        1

flag             CF   ZF   SF   OF   PF
after cmp         1    0    0    0    0
```

Here SF and OF are both 0, so `setnl cl` stores 1 in `cl`: as signed bytes, 0 >= -1. As unsigned
bytes the order is the other way: 0 < 255.

## Related

- [`setge`](setge.md) -- the same opcode, `0F 9D`.
- [`setl`](setl.md) -- the opposite condition.
- [`setnb`](setnb.md) -- the unsigned counterpart.
- [`jnl`](jnl.md) -- jumps on the same condition.
- [`cmovnl`](cmovnl.md) -- moves on the same condition.
