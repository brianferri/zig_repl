# `jle` -- **J**ump if **L**ess or **E**qual

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                                 |
| ---------- | ----------- | --------------------------------------------------------------------------- |
| `7E cb`    | `JLE rel8`  | Jump short if less or equal (ZF=1 or SF!= OF).                              |
| `0F 8E cw` | `JLE rel16` | Jump near if less or equal (ZF=1 or SF!= OF). Not supported in 64-bit mode. |
| `0F 8E cd` | `JLE rel32` | Jump near if less or equal (ZF=1 or SF!= OF).                               |

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the jump happens when
`a <= b` as signed numbers.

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

Here SF=1 and OF=0 differ, so `jle` jumps: as signed bytes, -5 <= 5. As unsigned bytes the order is
the other way: 251 > 5.

## Related

- [`jng`](jng.md) -- the same opcodes, `7E` and `0F 8E`.
- [`jg`](jg.md) -- the opposite condition.
- [`jbe`](jbe.md) -- the unsigned counterpart.
- [`cmovle`](cmovle.md) -- moves on the same condition.
- [`setle`](setle.md) -- sets a byte on the same condition.
