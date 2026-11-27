# `je` -- **J**ump if **E**qual

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                              |
| ---------- | ----------- | -------------------------------------------------------- |
| `74 cb`    | `JE rel8`   | Jump short if equal (ZF=1).                              |
| `0F 84 cw` | `JE rel16`  | Jump near if equal (ZF=1). Not supported in 64-bit mode. |
| `0F 84 cd` | `JE rel32`  | Jump near if equal (ZF=1).                               |

After `cmp a, b`, the jump happens when `a == b`.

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

Here ZF=1, so `je` jumps: the two bytes are equal, so their difference is 0.

## Related

- [`jz`](jz.md) -- the same opcodes, `74` and `0F 84`.
- [`jne`](jne.md) -- the opposite condition.
- [`cmove`](cmove.md) -- moves on the same condition.
- [`sete`](sete.md) -- sets a byte on the same condition.
