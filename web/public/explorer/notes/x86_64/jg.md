# `jg` -- **J**ump if **G**reater

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                          |
| ---------- | ----------- | -------------------------------------------------------------------- |
| `7F cb`    | `JG rel8`   | Jump short if greater (ZF=0 and SF=OF).                              |
| `0F 8F cw` | `JG rel16`  | Jump near if greater (ZF=0 and SF=OF). Not supported in 64-bit mode. |
| `0F 8F cd` | `JG rel32`  | Jump near if greater (ZF=0 and SF=OF).                               |

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the jump happens when
`a > b` as signed numbers.

For `cmp al, bl` with `al = 0x05` and `bl = 0xfb`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0101    0x05          5        5
bl              1111 1011    0xfb        251       -5
             ----------------------------------------
al - bl         0000 1010    0x0a         10       10
true difference                         -246       10

flag             CF   ZF   SF   OF   PF
after cmp         1    0    0    0    1
```

Here ZF=0, and SF and OF are both 0, so `jg` jumps: as signed bytes, 5 > -5. As unsigned bytes the
order is the other way: 5 < 251.

## Related

- [`jnle`](jnle.md) -- the same opcodes, `7F` and `0F 8F`.
- [`jle`](jle.md) -- the opposite condition.
- [`ja`](ja.md) -- the unsigned counterpart.
- [`cmovg`](cmovg.md) -- moves on the same condition.
- [`setg`](setg.md) -- sets a byte on the same condition.
