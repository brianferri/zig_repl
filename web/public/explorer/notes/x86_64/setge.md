# `setge` -- **Set** Byte if **G**reater or **E**qual

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction  | Description                           |
| ------- | ------------ | ------------------------------------- |
| `0F 9D` | `SETGE r/m8` | Set byte if greater or equal (SF=OF). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the byte is 1 when
`a >= b` as signed numbers.

For `cmp al, bl` with `al = 0x05` and `bl = 0x05`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0101    0x05          5        5
bl              0000 0101    0x05          5        5
             ----------------------------------------
al - bl         0000 0000    0x00          0        0
true difference                            0        0

flag             CF   ZF   SF   OF   PF
after cmp         0    1    0    0    1
```

Here SF and OF are both 0, so `setge cl` stores 1 in `cl`: as signed bytes, 5 >= 5.

## Related

- [`setnl`](setnl.md) -- the same opcode, `0F 9D`.
- [`setl`](setl.md) -- the opposite condition.
- [`setae`](setae.md) -- the unsigned counterpart.
- [`jge`](jge.md) -- jumps on the same condition.
- [`cmovge`](cmovge.md) -- moves on the same condition.
