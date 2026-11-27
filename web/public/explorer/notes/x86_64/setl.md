# `setl` -- **Set** Byte if **L**ess

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction | Description                 |
| ------- | ----------- | --------------------------- |
| `0F 9C` | `SETL r/m8` | Set byte if less (SF!= OF). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the byte is 1 when
`a < b` as signed numbers.

For `cmp al, bl` with `al = 0xfb` and `bl = 0x05`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1111 1011    0xfb        251       -5
bl              0000 0101    0x05          5        5
             ----------------------------------------
al - bl         1111 0110    0xf6        246      -10
true difference                          246      -10

flag             CF   ZF   SF   OF   PF
after cmp         0    0    1    0    1
```

Here SF=1 and OF=0 differ, so `setl cl` stores 1 in `cl`: as signed bytes, -5 < 5. As unsigned bytes
the order is the other way: 251 > 5.

## Related

- [`setnge`](setnge.md) -- the same opcode, `0F 9C`.
- [`setge`](setge.md) -- the opposite condition.
- [`setb`](setb.md) -- the unsigned counterpart.
- [`jl`](jl.md) -- jumps on the same condition.
- [`cmovl`](cmovl.md) -- moves on the same condition.
