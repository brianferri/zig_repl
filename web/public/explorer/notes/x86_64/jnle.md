# `jnle` -- **J**ump if **N**ot **L**ess or **E**qual

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction  | Description                                                                    |
| ---------- | ------------ | ------------------------------------------------------------------------------ |
| `7F cb`    | `JNLE rel8`  | Jump short if not less or equal (ZF=0 and SF=OF).                              |
| `0F 8F cw` | `JNLE rel16` | Jump near if not less or equal (ZF=0 and SF=OF). Not supported in 64-bit mode. |
| `0F 8F cd` | `JNLE rel32` | Jump near if not less or equal (ZF=0 and SF=OF).                               |

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the jump happens when
`a > b` as signed numbers.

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

Here ZF=0, and SF and OF are both 0, so `jnle` jumps: as signed bytes, 0 > -1. As unsigned bytes the
order is the other way: 0 < 255.

## Related

- [`jg`](jg.md) -- the same opcodes, `7F` and `0F 8F`.
- [`jle`](jle.md) -- the opposite condition.
- [`jnbe`](jnbe.md) -- the unsigned counterpart.
- [`cmovnle`](cmovnle.md) -- moves on the same condition.
- [`setnle`](setnle.md) -- sets a byte on the same condition.
