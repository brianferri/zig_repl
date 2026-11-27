# `ja` -- **J**ump if **A**bove

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                       |
| ---------- | ----------- | ----------------------------------------------------------------- |
| `77 cb`    | `JA rel8`   | Jump short if above (CF=0 and ZF=0).                              |
| `0F 87 cw` | `JA rel16`  | Jump near if above (CF=0 and ZF=0). Not supported in 64-bit mode. |
| `0F 87 cd` | `JA rel32`  | Jump near if above (CF=0 and ZF=0).                               |

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the jump happens when
`a > b` as unsigned numbers.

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

Here CF=0 and ZF=0, so `ja` jumps: as unsigned bytes, 251 > 5. As signed bytes the order is the
other way: -5 < 5.

## Related

- [`jnbe`](jnbe.md) -- the same opcodes, `77` and `0F 87`.
- [`jbe`](jbe.md) -- the opposite condition.
- [`jg`](jg.md) -- the signed counterpart.
- [`cmova`](cmova.md) -- moves on the same condition.
- [`seta`](seta.md) -- sets a byte on the same condition.
