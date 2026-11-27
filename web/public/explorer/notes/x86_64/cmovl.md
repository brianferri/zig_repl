# `cmovl` -- **C**onditional **Mov**e if **L**ess

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction        | Description             |
| ------------------ | ------------------ | ----------------------- |
| `0F 4C /r`         | `CMOVL r16, r/m16` | Move if less (SF!= OF). |
| `0F 4C /r`         | `CMOVL r32, r/m32` | Move if less (SF!= OF). |
| `REX.W + 0F 4C /r` | `CMOVL r64, r/m64` | Move if less (SF!= OF). |

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the move happens when
`a < b` as signed numbers.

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

Here SF=1 and OF=0 differ, so `cmovl ecx, edx` copies `edx` into `ecx`: as signed bytes, 3 < 5.

## Related

- [`cmovnge`](cmovnge.md) -- the same opcode, `0F 4C`.
- [`cmovge`](cmovge.md) -- the opposite condition.
- [`cmovb`](cmovb.md) -- the unsigned counterpart.
- [`jl`](jl.md) -- jumps on the same condition.
- [`setl`](setl.md) -- sets a byte on the same condition.
