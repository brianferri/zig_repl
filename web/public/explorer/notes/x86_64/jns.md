# `jns` -- **J**ump if **N**ot **S**ign

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                 |
| ---------- | ----------- | ----------------------------------------------------------- |
| `79 cb`    | `JNS rel8`  | Jump short if not sign (SF=0).                              |
| `0F 89 cw` | `JNS rel16` | Jump near if not sign (SF=0). Not supported in 64-bit mode. |
| `0F 89 cd` | `JNS rel32` | Jump near if not sign (SF=0).                               |

For `cmp al, bl` with `al = 0x80` and `bl = 0x01`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1000 0000    0x80        128     -128
bl              0000 0001    0x01          1        1
             ----------------------------------------
al - bl         0111 1111    0x7f        127      127
true difference                          127     -129

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    1    0
```

Here SF=0, so `jns` jumps: bit 7 of the stored difference, 0x7f, is 0; the true difference, -129,
doesn't fit in a signed byte, so SF differs from its sign.

## Related

- [`js`](js.md) -- the opposite condition.
- [`cmovns`](cmovns.md) -- moves on the same condition.
- [`setns`](setns.md) -- sets a byte on the same condition.
