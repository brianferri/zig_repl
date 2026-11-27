# `jp` -- **J**ump if **P**arity

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                               |
| ---------- | ----------- | --------------------------------------------------------- |
| `7A cb`    | `JP rel8`   | Jump short if parity (PF=1).                              |
| `0F 8A cw` | `JP rel16`  | Jump near if parity (PF=1). Not supported in 64-bit mode. |
| `0F 8A cd` | `JP rel32`  | Jump near if parity (PF=1).                               |

For `cmp al, bl` with `al = 0xff` and `bl = 0x00`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1111 1111    0xff        255       -1
bl              0000 0000    0x00          0        0
             ----------------------------------------
al - bl         1111 1111    0xff        255       -1
true difference                          255       -1

flag             CF   ZF   SF   OF   PF
after cmp         0    0    1    0    1
```

Here PF=1, so `jp` jumps: the stored difference, 0xff, has 8 bits set, an even count.

## Related

- [`jpe`](jpe.md) -- the same opcodes, `7A` and `0F 8A`.
- [`jnp`](jnp.md) -- the opposite condition.
- [`cmovp`](cmovp.md) -- moves on the same condition.
- [`setp`](setp.md) -- sets a byte on the same condition.
