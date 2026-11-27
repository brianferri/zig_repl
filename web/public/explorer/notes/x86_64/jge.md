# `jge` -- **J**ump if **G**reater or **E**qual

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                          |
| ---------- | ----------- | -------------------------------------------------------------------- |
| `7D cb`    | `JGE rel8`  | Jump short if greater or equal (SF=OF).                              |
| `0F 8D cw` | `JGE rel16` | Jump near if greater or equal (SF=OF). Not supported in 64-bit mode. |
| `0F 8D cd` | `JGE rel32` | Jump near if greater or equal (SF=OF).                               |

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the jump happens when
`a >= b` as signed numbers.

For `cmp al, bl` with `al = 0x64` and `bl = 0x9c`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0110 0100    0x64        100      100
bl              1001 1100    0x9c        156     -100
             ----------------------------------------
al - bl         1100 1000    0xc8        200      -56
true difference                          -56      200

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    1    0
```

Here SF and OF are both 1, so `jge` jumps: as signed bytes, 100 >= -100; the true difference, 200,
doesn't fit in a signed byte, which flips the stored sign bit and sets OF.

## Related

- [`jnl`](jnl.md) -- the same opcodes, `7D` and `0F 8D`.
- [`jl`](jl.md) -- the opposite condition.
- [`jae`](jae.md) -- the unsigned counterpart.
- [`cmovge`](cmovge.md) -- moves on the same condition.
- [`setge`](setge.md) -- sets a byte on the same condition.
