# `cmovno` -- **C**onditional **Mov**e if **N**ot **O**verflow

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction         | Description                  |
| ------------------ | ------------------- | ---------------------------- |
| `0F 41 /r`         | `CMOVNO r16, r/m16` | Move if not overflow (OF=0). |
| `0F 41 /r`         | `CMOVNO r32, r/m32` | Move if not overflow (OF=0). |
| `REX.W + 0F 41 /r` | `CMOVNO r64, r/m64` | Move if not overflow (OF=0). |

For `cmp al, bl` with `al = 0x10` and `bl = 0x20`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0001 0000    0x10         16       16
bl              0010 0000    0x20         32       32
             ----------------------------------------
al - bl         1111 0000    0xf0        240      -16
true difference                          -16      -16

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    0    1
```

Here OF=0, so `cmovno ecx, edx` copies `edx` into `ecx`: the true signed difference, -16, fits in a
signed byte.

## Related

- [`cmovo`](cmovo.md) -- the opposite condition.
- [`jno`](jno.md) -- jumps on the same condition.
- [`setno`](setno.md) -- sets a byte on the same condition.
