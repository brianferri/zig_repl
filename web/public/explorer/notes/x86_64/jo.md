# `jo` -- **J**ump if **O**verflow

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                 |
| ---------- | ----------- | ----------------------------------------------------------- |
| `70 cb`    | `JO rel8`   | Jump short if overflow (OF=1).                              |
| `0F 80 cw` | `JO rel16`  | Jump near if overflow (OF=1). Not supported in 64-bit mode. |
| `0F 80 cd` | `JO rel32`  | Jump near if overflow (OF=1).                               |

For `cmp al, bl` with `al = 0x7f` and `bl = 0xff`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0111 1111    0x7f        127      127
bl              1111 1111    0xff        255       -1
             ----------------------------------------
al - bl         1000 0000    0x80        128     -128
true difference                         -128      128

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    1    0
```

Here OF=1, so `jo` jumps: the true signed difference, 128, doesn't fit in a signed byte.

## Related

- [`jno`](jno.md) -- the opposite condition.
- [`cmovo`](cmovo.md) -- moves on the same condition.
- [`seto`](seto.md) -- sets a byte on the same condition.
- [`into`](into.md) -- raises the overflow exception on the same condition.
