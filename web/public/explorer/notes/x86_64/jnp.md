# `jnp` -- **J**ump if **N**ot **P**arity

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                   |
| ---------- | ----------- | ------------------------------------------------------------- |
| `7B cb`    | `JNP rel8`  | Jump short if not parity (PF=0).                              |
| `0F 8B cw` | `JNP rel16` | Jump near if not parity (PF=0). Not supported in 64-bit mode. |
| `0F 8B cd` | `JNP rel32` | Jump near if not parity (PF=0).                               |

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

Here PF=0, so `jnp` jumps: the stored difference, 0x01, has 1 bit set, an odd count.

## Related

- [`jpo`](jpo.md) -- the same opcodes, `7B` and `0F 8B`.
- [`jp`](jp.md) -- the opposite condition.
- [`cmovnp`](cmovnp.md) -- moves on the same condition.
- [`setnp`](setnp.md) -- sets a byte on the same condition.
