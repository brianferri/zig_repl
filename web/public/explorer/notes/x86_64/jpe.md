# `jpe` -- **J**ump if **P**arity **E**ven

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                    |
| ---------- | ----------- | -------------------------------------------------------------- |
| `7A cb`    | `JPE rel8`  | Jump short if parity even (PF=1).                              |
| `0F 8A cw` | `JPE rel16` | Jump near if parity even (PF=1). Not supported in 64-bit mode. |
| `0F 8A cd` | `JPE rel32` | Jump near if parity even (PF=1).                               |

For `cmp al, bl` with `al = 0x50` and `bl = 0x20`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0101 0000    0x50         80       80
bl              0010 0000    0x20         32       32
             ----------------------------------------
al - bl         0011 0000    0x30         48       48
true difference                           48       48

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    0    1
```

Here PF=1, so `jpe` jumps: the stored difference, 0x30, has 2 bits set, an even count.

## Related

- [`jp`](jp.md) -- the same opcodes, `7A` and `0F 8A`.
- [`jpo`](jpo.md) -- the opposite condition.
- [`cmovpe`](cmovpe.md) -- moves on the same condition.
- [`setpe`](setpe.md) -- sets a byte on the same condition.
