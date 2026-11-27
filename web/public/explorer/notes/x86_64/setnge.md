# `setnge` -- **Set** Byte if **N**ot **G**reater or **E**qual

[SETcc -- Set Byte on Condition](sdm/setcc.md)

## Opcodes

| Opcode  | Instruction   | Description                                 |
| ------- | ------------- | ------------------------------------------- |
| `0F 9C` | `SETNGE r/m8` | Set byte if not greater or equal (SF!= OF). |

> With a REX prefix in 64-bit mode, attempts to access AH, BH, CH, or DH will instead access SPL,
> DIL, BPL, or SIL, respectively.

The row carries that note in the SDM.

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the byte is 1 when
`a < b` as signed numbers.

For `cmp al, bl` with `al = 0xc8` and `bl = 0x64`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1100 1000    0xc8        200      -56
bl              0110 0100    0x64        100      100
             ----------------------------------------
al - bl         0110 0100    0x64        100      100
true difference                          100     -156

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    1    0
```

Here SF=0 and OF=1 differ, so `setnge cl` stores 1 in `cl`: as signed bytes, -56 < 100; the true
difference, -156, doesn't fit in a signed byte, which flips the stored sign bit and sets OF.

## Related

- [`setl`](setl.md) -- the same opcode, `0F 9C`.
- [`setnl`](setnl.md) -- the opposite condition.
- [`setnae`](setnae.md) -- the unsigned counterpart.
- [`jnge`](jnge.md) -- jumps on the same condition.
- [`cmovnge`](cmovnge.md) -- moves on the same condition.
