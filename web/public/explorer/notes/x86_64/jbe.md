# `jbe` -- **J**ump if **B**elow or **E**qual

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                               |
| ---------- | ----------- | ------------------------------------------------------------------------- |
| `76 cb`    | `JBE rel8`  | Jump short if below or equal (CF=1 or ZF=1).                              |
| `0F 86 cw` | `JBE rel16` | Jump near if below or equal (CF=1 or ZF=1). Not supported in 64-bit mode. |
| `0F 86 cd` | `JBE rel32` | Jump near if below or equal (CF=1 or ZF=1).                               |

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the jump happens when
`a <= b` as unsigned numbers.

For `cmp al, bl` with `al = 0x03` and `bl = 0x05`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0011    0x03          3        3
bl              0000 0101    0x05          5        5
             ----------------------------------------
al - bl         1111 1110    0xfe        254       -2
true difference                           -2       -2

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    0    0
```

Here CF=1, so `jbe` jumps: as unsigned bytes, 3 <= 5.

## Related

- [`jna`](jna.md) -- the same opcodes, `76` and `0F 86`.
- [`ja`](ja.md) -- the opposite condition.
- [`jle`](jle.md) -- the signed counterpart.
- [`cmovbe`](cmovbe.md) -- moves on the same condition.
- [`setbe`](setbe.md) -- sets a byte on the same condition.
