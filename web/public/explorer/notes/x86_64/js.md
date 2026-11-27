# `js` -- **J**ump if **S**ign

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                             |
| ---------- | ----------- | ------------------------------------------------------- |
| `78 cb`    | `JS rel8`   | Jump short if sign (SF=1).                              |
| `0F 88 cw` | `JS rel16`  | Jump near if sign (SF=1). Not supported in 64-bit mode. |
| `0F 88 cd` | `JS rel32`  | Jump near if sign (SF=1).                               |

For `cmp al, bl` with `al = 0x80` and `bl = 0x00`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1000 0000    0x80        128     -128
bl              0000 0000    0x00          0        0
             ----------------------------------------
al - bl         1000 0000    0x80        128     -128
true difference                          128     -128

flag             CF   ZF   SF   OF   PF
after cmp         0    0    1    0    0
```

Here SF=1, so `js` jumps: bit 7 of the stored difference, 0x80, is 1.

## Related

- [`jns`](jns.md) -- the opposite condition.
- [`cmovs`](cmovs.md) -- moves on the same condition.
- [`sets`](sets.md) -- sets a byte on the same condition.
