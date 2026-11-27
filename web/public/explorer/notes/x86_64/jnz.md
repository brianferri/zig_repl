# `jnz` -- **J**ump if **N**ot **Z**ero

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                 |
| ---------- | ----------- | ----------------------------------------------------------- |
| `75 cb`    | `JNZ rel8`  | Jump short if not zero (ZF=0).                              |
| `0F 85 cw` | `JNZ rel16` | Jump near if not zero (ZF=0). Not supported in 64-bit mode. |
| `0F 85 cd` | `JNZ rel32` | Jump near if not zero (ZF=0).                               |

For `cmp al, bl` with `al = 0x10` and `bl = 0x01`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0001 0000    0x10         16       16
bl              0000 0001    0x01          1        1
             ----------------------------------------
al - bl         0000 1111    0x0f         15       15
true difference                           15       15

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    0    1
```

Here ZF=0, so `jnz` jumps: the two bytes differ, so their difference isn't 0.

## Related

- [`jne`](jne.md) -- the same opcodes, `75` and `0F 85`.
- [`jz`](jz.md) -- the opposite condition.
- [`cmovnz`](cmovnz.md) -- moves on the same condition.
- [`setnz`](setnz.md) -- sets a byte on the same condition.
