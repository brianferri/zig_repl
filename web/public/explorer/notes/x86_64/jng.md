# `jng` -- **J**ump if **N**ot **G**reater

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                               |
| ---------- | ----------- | ------------------------------------------------------------------------- |
| `7E cb`    | `JNG rel8`  | Jump short if not greater (ZF=1 or SF!= OF).                              |
| `0F 8E cw` | `JNG rel16` | Jump near if not greater (ZF=1 or SF!= OF). Not supported in 64-bit mode. |
| `0F 8E cd` | `JNG rel32` | Jump near if not greater (ZF=1 or SF!= OF).                               |

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the jump happens when
`a <= b` as signed numbers.

For `cmp al, bl` with `al = 0x00` and `bl = 0x00`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0000    0x00          0        0
bl              0000 0000    0x00          0        0
             ----------------------------------------
al - bl         0000 0000    0x00          0        0
true difference                            0        0

flag             CF   ZF   SF   OF   PF
after cmp         0    1    0    0    1
```

Here ZF=1, so `jng` jumps: as signed bytes, 0 <= 0.

## Related

- [`jle`](jle.md) -- the same opcodes, `7E` and `0F 8E`.
- [`jg`](jg.md) -- the opposite condition.
- [`jna`](jna.md) -- the unsigned counterpart.
- [`cmovng`](cmovng.md) -- moves on the same condition.
- [`setng`](setng.md) -- sets a byte on the same condition.
