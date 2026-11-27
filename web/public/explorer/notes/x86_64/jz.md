# `jz` -- **J**ump if **Z**ero

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                          |
| ---------- | ----------- | ---------------------------------------------------- |
| `74 cb`    | `JZ rel8`   | Jump short if zero (ZF = 1).                         |
| `0F 84 cw` | `JZ rel16`  | Jump near if 0 (ZF=1). Not supported in 64-bit mode. |
| `0F 84 cd` | `JZ rel32`  | Jump near if 0 (ZF=1).                               |

The SDM's table lists the two near forms twice, with identical rows.

For `cmp al, bl` with `al = 0x07` and `bl = 0x07`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0111    0x07          7        7
bl              0000 0111    0x07          7        7
             ----------------------------------------
al - bl         0000 0000    0x00          0        0
true difference                            0        0

flag             CF   ZF   SF   OF   PF
after cmp         0    1    0    0    1
```

Here ZF=1, so `jz` jumps: the two bytes are equal, so their difference is 0.

## Related

- [`je`](je.md) -- the same opcodes, `74` and `0F 84`.
- [`jnz`](jnz.md) -- the opposite condition.
- [`cmovz`](cmovz.md) -- moves on the same condition.
- [`setz`](setz.md) -- sets a byte on the same condition.
