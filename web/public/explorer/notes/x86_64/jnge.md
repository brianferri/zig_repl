# `jnge` -- **J**ump if **N**ot **G**reater or **E**qual

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction  | Description                                                                |
| ---------- | ------------ | -------------------------------------------------------------------------- |
| `7C cb`    | `JNGE rel8`  | Jump short if not greater or equal (SF!= OF).                              |
| `0F 8C cw` | `JNGE rel16` | Jump near if not greater or equal (SF!= OF). Not supported in 64-bit mode. |
| `0F 8C cd` | `JNGE rel32` | Jump near if not greater or equal (SF!= OF).                               |

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the jump happens when
`a < b` as signed numbers.

For `cmp al, bl` with `al = 0xff` and `bl = 0x00`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1111 1111    0xff        255       -1
bl              0000 0000    0x00          0        0
             ----------------------------------------
al - bl         1111 1111    0xff        255       -1
true difference                          255       -1

flag             CF   ZF   SF   OF   PF
after cmp         0    0    1    0    1
```

Here SF=1 and OF=0 differ, so `jnge` jumps: as signed bytes, -1 < 0. As unsigned bytes the order is
the other way: 255 > 0.

## Related

- [`jl`](jl.md) -- the same opcodes, `7C` and `0F 8C`.
- [`jge`](jge.md) -- the opposite condition.
- [`jnae`](jnae.md) -- the unsigned counterpart.
- [`cmovnge`](cmovnge.md) -- moves on the same condition.
- [`setnge`](setnge.md) -- sets a byte on the same condition.
