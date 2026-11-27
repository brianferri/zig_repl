# `jpo` -- **J**ump if **P**arity **O**dd

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                   |
| ---------- | ----------- | ------------------------------------------------------------- |
| `7B cb`    | `JPO rel8`  | Jump short if parity odd (PF=0).                              |
| `0F 8B cw` | `JPO rel16` | Jump near if parity odd (PF=0). Not supported in 64-bit mode. |
| `0F 8B cd` | `JPO rel32` | Jump near if parity odd (PF=0).                               |

For `cmp al, bl` with `al = 0x20` and `bl = 0x01`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0010 0000    0x20         32       32
bl              0000 0001    0x01          1        1
             ----------------------------------------
al - bl         0001 1111    0x1f         31       31
true difference                           31       31

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    0    0
```

Here PF=0, so `jpo` jumps: the stored difference, 0x1f, has 5 bits set, an odd count.

## Related

- [`jnp`](jnp.md) -- the same opcodes, `7B` and `0F 8B`.
- [`jpe`](jpe.md) -- the opposite condition.
- [`cmovpo`](cmovpo.md) -- moves on the same condition.
- [`setpo`](setpo.md) -- sets a byte on the same condition.
