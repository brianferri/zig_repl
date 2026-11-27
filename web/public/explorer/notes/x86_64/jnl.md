# `jnl` -- **J**ump if **N**ot **L**ess

[Jcc -- Jump if Condition Is Met](sdm/jcc.md)

## Opcodes

| Opcode     | Instruction | Description                                                  |
| ---------- | ----------- | ------------------------------------------------------------ |
| `7D cb`    | `JNL rel8`  | Jump short if not less (SF=OF).                              |
| `0F 8D cw` | `JNL rel16` | Jump near if not less (SF=OF). Not supported in 64-bit mode. |
| `0F 8D cd` | `JNL rel32` | Jump near if not less (SF=OF).                               |

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the jump happens when
`a >= b` as signed numbers.

For `cmp al, bl` with `al = 0x7f` and `bl = 0x80`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0111 1111    0x7f        127      127
bl              1000 0000    0x80        128     -128
             ----------------------------------------
al - bl         1111 1111    0xff        255       -1
true difference                           -1      255

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    1    1
```

Here SF and OF are both 1, so `jnl` jumps: as signed bytes, 127 >= -128; the true difference, 255,
doesn't fit in a signed byte, which flips the stored sign bit and sets OF.

## Related

- [`jge`](jge.md) -- the same opcodes, `7D` and `0F 8D`.
- [`jl`](jl.md) -- the opposite condition.
- [`jnb`](jnb.md) -- the unsigned counterpart.
- [`cmovnl`](cmovnl.md) -- moves on the same condition.
- [`setnl`](setnl.md) -- sets a byte on the same condition.
