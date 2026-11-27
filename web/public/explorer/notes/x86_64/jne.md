# `jne` -- **J**ump if **N**ot **E**qual

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                  |
| ---------- | ----------- | ------------------------------------------------------------ |
| `75 cb`    | `JNE rel8`  | Jump short if not equal (ZF=0).                              |
| `0F 85 cw` | `JNE rel16` | Jump near if not equal (ZF=0). Not supported in 64-bit mode. |
| `0F 85 cd` | `JNE rel32` | Jump near if not equal (ZF=0).                               |

After `cmp a, b`, the jump happens when `a != b`.

For `cmp al, bl` with `al = 0x01` and `bl = 0x81`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0001    0x01          1        1
bl              1000 0001    0x81        129     -127
             ----------------------------------------
al - bl         1000 0000    0x80        128     -128
true difference                         -128      128

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    1    0
```

Here ZF=0, so `jne` jumps: the two bytes differ, so their difference isn't 0.

## Related

- [`jnz`](jnz.md) -- the same opcodes, `75` and `0F 85`.
- [`je`](je.md) -- the opposite condition.
- [`cmovne`](cmovne.md) -- moves on the same condition.
- [`setne`](setne.md) -- sets a byte on the same condition.
