# `jb` -- **J**ump if **B**elow

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                              |
| ---------- | ----------- | -------------------------------------------------------- |
| `72 cb`    | `JB rel8`   | Jump short if below (CF=1).                              |
| `0F 82 cw` | `JB rel16`  | Jump near if below (CF=1). Not supported in 64-bit mode. |
| `0F 82 cd` | `JB rel32`  | Jump near if below (CF=1).                               |

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the jump happens when
`a < b` as unsigned numbers.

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

Here CF=1, so `jb` jumps: as unsigned bytes, 5 < 251, so the subtraction borrows. As signed bytes
the order is the other way: 5 > -5.

## Related

- [`jc`](jc.md), [`jnae`](jnae.md) -- the same opcodes, `72` and `0F 82`.
- [`jae`](jae.md) -- the opposite condition.
- [`jl`](jl.md) -- the signed counterpart.
- [`cmovb`](cmovb.md) -- moves on the same condition.
- [`setb`](setb.md) -- sets a byte on the same condition.
