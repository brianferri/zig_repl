# `cmovpo` -- **C**onditional **Mov**e if **P**arity **O**dd

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction         | Description                |
| ------------------ | ------------------- | -------------------------- |
| `0F 4B /r`         | `CMOVPO r16, r/m16` | Move if parity odd (PF=0). |
| `0F 4B /r`         | `CMOVPO r32, r/m32` | Move if parity odd (PF=0). |
| `REX.W + 0F 4B /r` | `CMOVPO r64, r/m64` | Move if parity odd (PF=0). |

For `cmp al, bl` with `al = 0x0e` and `bl = 0x07`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 1110    0x0e         14       14
bl              0000 0111    0x07          7        7
             ----------------------------------------
al - bl         0000 0111    0x07          7        7
true difference                            7        7

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    0    0
```

Here PF=0, so `cmovpo ecx, edx` copies `edx` into `ecx`: the stored difference, 0x07, has 3 bits
set, an odd count.

## Related

- [`cmovnp`](cmovnp.md) -- the same opcode, `0F 4B`.
- [`cmovpe`](cmovpe.md) -- the opposite condition.
- [`jpo`](jpo.md) -- jumps on the same condition.
- [`setpo`](setpo.md) -- sets a byte on the same condition.
