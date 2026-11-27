# `jnc` -- **J**ump if **N**ot **C**arry

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                  |
| ---------- | ----------- | ------------------------------------------------------------ |
| `73 cb`    | `JNC rel8`  | Jump short if not carry (CF=0).                              |
| `0F 83 cw` | `JNC rel16` | Jump near if not carry (CF=0). Not supported in 64-bit mode. |
| `0F 83 cd` | `JNC rel32` | Jump near if not carry (CF=0).                               |

For `cmp al, bl` with `al = 0x90` and `bl = 0x10`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1001 0000    0x90        144     -112
bl              0001 0000    0x10         16       16
             ----------------------------------------
al - bl         1000 0000    0x80        128     -128
true difference                          128     -128

flag             CF   ZF   SF   OF   PF
after cmp         0    0    1    0    0
```

Here CF=0, so `jnc` jumps: as unsigned bytes, 144 >= 16, so the subtraction doesn't borrow. As
signed bytes the order is the other way: -112 < 16.

## Related

- [`jae`](jae.md), [`jnb`](jnb.md) -- the same opcodes, `73` and `0F 83`.
- [`jc`](jc.md) -- the opposite condition.
- [`cmovnc`](cmovnc.md) -- moves on the same condition.
- [`setnc`](setnc.md) -- sets a byte on the same condition.
