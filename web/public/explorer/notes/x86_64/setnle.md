# `setnle` -- **Set** Byte if **N**ot **L**ess or **E**qual

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction   | Description                                     |
| ------- | ------------- | ----------------------------------------------- |
| `0F 9F` | `SETNLE r/m8` | Set byte if not less or equal (ZF=0 and SF=OF). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the byte is 1 when
`a > b` as signed numbers.

For `cmp al, bl` with `al = 0x10` and `bl = 0x0f`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0001 0000    0x10         16       16
bl              0000 1111    0x0f         15       15
             ----------------------------------------
al - bl         0000 0001    0x01          1        1
true difference                            1        1

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    0    0
```

Here ZF=0, and SF and OF are both 0, so `setnle cl` stores 1 in `cl`: as signed bytes, 16 > 15.

## Related

- [`setg`](setg.md) -- the same opcode, `0F 9F`.
- [`setng`](setng.md) -- the opposite condition.
- [`setnbe`](setnbe.md) -- the unsigned counterpart.
- [`jnle`](jnle.md) -- jumps on the same condition.
- [`cmovnle`](cmovnle.md) -- moves on the same condition.
