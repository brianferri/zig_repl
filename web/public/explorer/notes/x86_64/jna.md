# `jna` -- **J**ump if **N**ot **A**bove

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                          |
| ---------- | ----------- | -------------------------------------------------------------------- |
| `76 cb`    | `JNA rel8`  | Jump short if not above (CF=1 or ZF=1).                              |
| `0F 86 cw` | `JNA rel16` | Jump near if not above (CF=1 or ZF=1). Not supported in 64-bit mode. |
| `0F 86 cd` | `JNA rel32` | Jump near if not above (CF=1 or ZF=1).                               |

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the jump happens when
`a <= b` as unsigned numbers.

For `cmp al, bl` with `al = 0xc8` and `bl = 0xc8`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1100 1000    0xc8        200      -56
bl              1100 1000    0xc8        200      -56
             ----------------------------------------
al - bl         0000 0000    0x00          0        0
true difference                            0        0

flag             CF   ZF   SF   OF   PF
after cmp         0    1    0    0    1
```

Here ZF=1, so `jna` jumps: as unsigned bytes, 200 <= 200.

## Related

- [`jbe`](jbe.md) -- the same opcodes, `76` and `0F 86`.
- [`ja`](ja.md) -- the opposite condition.
- [`jng`](jng.md) -- the signed counterpart.
- [`cmovna`](cmovna.md) -- moves on the same condition.
- [`setna`](setna.md) -- sets a byte on the same condition.
