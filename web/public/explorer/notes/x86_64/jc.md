# `jc` -- **J**ump if **C**arry

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                              |
| ---------- | ----------- | -------------------------------------------------------- |
| `72 cb`    | `JC rel8`   | Jump short if carry (CF=1).                              |
| `0F 82 cw` | `JC rel16`  | Jump near if carry (CF=1). Not supported in 64-bit mode. |
| `0F 82 cd` | `JC rel32`  | Jump near if carry (CF=1).                               |

For `cmp al, bl` with `al = 0x7f` and `bl = 0x80`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0111 1111    0x7f        127      127
bl              1000 0000    0x80        128     -128
             ----------------------------------------
al - bl         1111 1111    0xff        255       -1
true difference                           -1      255

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    1    1
```

Here CF=1, so `jc` jumps: as unsigned bytes, 127 < 128, so the subtraction borrows. As signed bytes
the order is the other way: 127 > -128.

## Related

- [`jb`](jb.md), [`jnae`](jnae.md) -- the same opcodes, `72` and `0F 82`.
- [`jnc`](jnc.md) -- the opposite condition.
- [`cmovc`](cmovc.md) -- moves on the same condition.
- [`setc`](setc.md) -- sets a byte on the same condition.
