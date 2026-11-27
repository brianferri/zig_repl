# `jl` -- **J**ump if **L**ess

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                |
| ---------- | ----------- | ---------------------------------------------------------- |
| `7C cb`    | `JL rel8`   | Jump short if less (SF!= OF).                              |
| `0F 8C cw` | `JL rel16`  | Jump near if less (SF!= OF). Not supported in 64-bit mode. |
| `0F 8C cd` | `JL rel32`  | Jump near if less (SF!= OF).                               |

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the jump happens when
`a < b` as signed numbers.

For `cmp al, bl` with `al = 0x9c` and `bl = 0x32`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1001 1100    0x9c        156     -100
bl              0011 0010    0x32         50       50
             ----------------------------------------
al - bl         0110 1010    0x6a        106      106
true difference                          106     -150

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    1    1
```

Here SF=0 and OF=1 differ, so `jl` jumps: as signed bytes, -100 < 50; the true difference, -150,
doesn't fit in a signed byte, which flips the stored sign bit and sets OF.

## Related

- [`jnge`](jnge.md) -- the same opcodes, `7C` and `0F 8C`.
- [`jge`](jge.md) -- the opposite condition.
- [`jb`](jb.md) -- the unsigned counterpart.
- [`cmovl`](cmovl.md) -- moves on the same condition.
- [`setl`](setl.md) -- sets a byte on the same condition.
