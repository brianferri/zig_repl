# `jnae` -- **J**ump if **N**ot **A**bove or **E**qual

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction  | Description                                                           |
| ---------- | ------------ | --------------------------------------------------------------------- |
| `72 cb`    | `JNAE rel8`  | Jump short if not above or equal (CF=1).                              |
| `0F 82 cw` | `JNAE rel16` | Jump near if not above or equal (CF=1). Not supported in 64-bit mode. |
| `0F 82 cd` | `JNAE rel32` | Jump near if not above or equal (CF=1).                               |

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the jump happens when
`a < b` as unsigned numbers.

For `cmp al, bl` with `al = 0x01` and `bl = 0xff`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0001    0x01          1        1
bl              1111 1111    0xff        255       -1
             ----------------------------------------
al - bl         0000 0010    0x02          2        2
true difference                         -254        2

flag             CF   ZF   SF   OF   PF
after cmp         1    0    0    0    0
```

Here CF=1, so `jnae` jumps: as unsigned bytes, 1 < 255, so the subtraction borrows. As signed bytes
the order is the other way: 1 > -1.

## Related

- [`jb`](jb.md), [`jc`](jc.md) -- the same opcodes, `72` and `0F 82`.
- [`jae`](jae.md) -- the opposite condition.
- [`jnge`](jnge.md) -- the signed counterpart.
- [`cmovnae`](cmovnae.md) -- moves on the same condition.
- [`setnae`](setnae.md) -- sets a byte on the same condition.
