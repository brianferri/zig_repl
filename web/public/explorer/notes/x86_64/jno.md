# `jno` -- **J**ump if **N**ot **O**verflow

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                     |
| ---------- | ----------- | --------------------------------------------------------------- |
| `71 cb`    | `JNO rel8`  | Jump short if not overflow (OF=0).                              |
| `0F 81 cw` | `JNO rel16` | Jump near if not overflow (OF=0). Not supported in 64-bit mode. |
| `0F 81 cd` | `JNO rel32` | Jump near if not overflow (OF=0).                               |

For `cmp al, bl` with `al = 0x80` and `bl = 0x80`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1000 0000    0x80        128     -128
bl              1000 0000    0x80        128     -128
             ----------------------------------------
al - bl         0000 0000    0x00          0        0
true difference                            0        0

flag             CF   ZF   SF   OF   PF
after cmp         0    1    0    0    1
```

Here OF=0, so `jno` jumps: the true signed difference, 0, fits in a signed byte.

## Related

- [`jo`](jo.md) -- the opposite condition.
- [`cmovno`](cmovno.md) -- moves on the same condition.
- [`setno`](setno.md) -- sets a byte on the same condition.
