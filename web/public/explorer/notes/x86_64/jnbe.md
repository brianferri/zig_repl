# `jnbe` -- **J**ump if **N**ot **B**elow or **E**qual

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction  | Description                                                                    |
| ---------- | ------------ | ------------------------------------------------------------------------------ |
| `77 cb`    | `JNBE rel8`  | Jump short if not below or equal (CF=0 and ZF=0).                              |
| `0F 87 cw` | `JNBE rel16` | Jump near if not below or equal (CF=0 and ZF=0). Not supported in 64-bit mode. |
| `0F 87 cd` | `JNBE rel32` | Jump near if not below or equal (CF=0 and ZF=0).                               |

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the jump happens when
`a > b` as unsigned numbers.

For `cmp al, bl` with `al = 0xff` and `bl = 0xfe`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1111 1111    0xff        255       -1
bl              1111 1110    0xfe        254       -2
             ----------------------------------------
al - bl         0000 0001    0x01          1        1
true difference                            1        1

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    0    0
```

Here CF=0 and ZF=0, so `jnbe` jumps: as unsigned bytes, 255 > 254.

## Related

- [`ja`](ja.md) -- the same opcodes, `77` and `0F 87`.
- [`jbe`](jbe.md) -- the opposite condition.
- [`jnle`](jnle.md) -- the signed counterpart.
- [`cmovnbe`](cmovnbe.md) -- moves on the same condition.
- [`setnbe`](setnbe.md) -- sets a byte on the same condition.
