# `cmovnl` -- **C**onditional **Mov**e if **N**ot **L**ess

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction         | Description               |
| ------------------ | ------------------- | ------------------------- |
| `0F 4D /r`         | `CMOVNL r16, r/m16` | Move if not less (SF=OF). |
| `0F 4D /r`         | `CMOVNL r32, r/m32` | Move if not less (SF=OF). |
| `REX.W + 0F 4D /r` | `CMOVNL r64, r/m64` | Move if not less (SF=OF). |

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the move happens when
`a >= b` as signed numbers.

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

Here SF and OF are both 0, so `cmovnl ecx, edx` copies `edx` into `ecx`: as signed bytes, 5 >= -5.
As unsigned bytes the order is the other way: 5 < 251.

## Related

- [`cmovge`](cmovge.md) -- the same opcode, `0F 4D`.
- [`cmovl`](cmovl.md) -- the opposite condition.
- [`cmovnb`](cmovnb.md) -- the unsigned counterpart.
- [`jnl`](jnl.md) -- jumps on the same condition.
- [`setnl`](setnl.md) -- sets a byte on the same condition.
