# `cmovge` -- **C**onditional **Mov**e if **G**reater or **E**qual

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction         | Description                       |
| ------------------ | ------------------- | --------------------------------- |
| `0F 4D /r`         | `CMOVGE r16, r/m16` | Move if greater or equal (SF=OF). |
| `0F 4D /r`         | `CMOVGE r32, r/m32` | Move if greater or equal (SF=OF). |
| `REX.W + 0F 4D /r` | `CMOVGE r64, r/m64` | Move if greater or equal (SF=OF). |

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the move happens when
`a >= b` as signed numbers.

For `cmp al, bl` with `al = 0x05` and `bl = 0x03`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0101    0x05          5        5
bl              0000 0011    0x03          3        3
             ----------------------------------------
al - bl         0000 0010    0x02          2        2
true difference                            2        2

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    0    0
```

Here SF and OF are both 0, so `cmovge ecx, edx` copies `edx` into `ecx`: as signed bytes, 5 >= 3.

## Related

- [`cmovnl`](cmovnl.md) -- the same opcode, `0F 4D`.
- [`cmovl`](cmovl.md) -- the opposite condition.
- [`cmovae`](cmovae.md) -- the unsigned counterpart.
- [`jge`](jge.md) -- jumps on the same condition.
- [`setge`](setge.md) -- sets a byte on the same condition.
