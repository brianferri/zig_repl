# `cmovle` -- **C**onditional **Mov**e if **L**ess or **E**qual

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction         | Description                              |
| ------------------ | ------------------- | ---------------------------------------- |
| `0F 4E /r`         | `CMOVLE r16, r/m16` | Move if less or equal (ZF=1 or SF!= OF). |
| `0F 4E /r`         | `CMOVLE r32, r/m32` | Move if less or equal (ZF=1 or SF!= OF). |
| `REX.W + 0F 4E /r` | `CMOVLE r64, r/m64` | Move if less or equal (ZF=1 or SF!= OF). |

The SDM uses "greater" and "less" for signed integers: after `cmp a, b`, the move happens when
`a <= b` as signed numbers.

For `cmp al, bl` with `al = 0x03` and `bl = 0x03`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0011    0x03          3        3
bl              0000 0011    0x03          3        3
             ----------------------------------------
al - bl         0000 0000    0x00          0        0
true difference                            0        0

flag             CF   ZF   SF   OF   PF
after cmp         0    1    0    0    1
```

Here ZF=1, so `cmovle ecx, edx` copies `edx` into `ecx`: as signed bytes, 3 <= 3.

## Related

- [`cmovng`](cmovng.md) -- the same opcode, `0F 4E`.
- [`cmovg`](cmovg.md) -- the opposite condition.
- [`cmovbe`](cmovbe.md) -- the unsigned counterpart.
- [`jle`](jle.md) -- jumps on the same condition.
- [`setle`](setle.md) -- sets a byte on the same condition.
