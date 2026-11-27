# `jnb` -- **J**ump if **N**ot **B**elow

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                  |
| ---------- | ----------- | ------------------------------------------------------------ |
| `73 cb`    | `JNB rel8`  | Jump short if not below (CF=0).                              |
| `0F 83 cw` | `JNB rel16` | Jump near if not below (CF=0). Not supported in 64-bit mode. |
| `0F 83 cd` | `JNB rel32` | Jump near if not below (CF=0).                               |

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the jump happens when
`a >= b` as unsigned numbers.

For `cmp al, bl` with `al = 0x80` and `bl = 0x7f`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1000 0000    0x80        128     -128
bl              0111 1111    0x7f        127      127
             ----------------------------------------
al - bl         0000 0001    0x01          1        1
true difference                            1     -255

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    1    0
```

Here CF=0, so `jnb` jumps: as unsigned bytes, 128 >= 127, so the subtraction doesn't borrow. As
signed bytes the order is the other way: -128 < 127.

## Related

- [`jae`](jae.md), [`jnc`](jnc.md) -- the same opcodes, `73` and `0F 83`.
- [`jb`](jb.md) -- the opposite condition.
- [`jnl`](jnl.md) -- the signed counterpart.
- [`cmovnb`](cmovnb.md) -- moves on the same condition.
- [`setnb`](setnb.md) -- sets a byte on the same condition.
