# `jae` -- **J**ump if **A**bove or **E**qual

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                       |
| ---------- | ----------- | ----------------------------------------------------------------- |
| `73 cb`    | `JAE rel8`  | Jump short if above or equal (CF=0).                              |
| `0F 83 cw` | `JAE rel16` | Jump near if above or equal (CF=0). Not supported in 64-bit mode. |
| `0F 83 cd` | `JAE rel32` | Jump near if above or equal (CF=0).                               |

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the jump happens when
`a >= b` as unsigned numbers.

For `cmp al, bl` with `al = 0xfb` and `bl = 0x05`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1111 1011    0xfb        251       -5
bl              0000 0101    0x05          5        5
             ----------------------------------------
al - bl         1111 0110    0xf6        246      -10
true difference                          246      -10

flag             CF   ZF   SF   OF   PF
after cmp         0    0    1    0    1
```

Here CF=0, so `jae` jumps: as unsigned bytes, 251 >= 5, so the subtraction doesn't borrow. As
signed bytes the order is the other way: -5 < 5.

## Related

- [`jnb`](jnb.md), [`jnc`](jnc.md) -- the same opcodes, `73` and `0F 83`.
- [`jb`](jb.md) -- the opposite condition.
- [`jge`](jge.md) -- the signed counterpart.
- [`cmovae`](cmovae.md) -- moves on the same condition.
- [`setae`](setae.md) -- sets a byte on the same condition.
