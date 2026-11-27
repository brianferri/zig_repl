# `cmovpe` -- **C**onditional **Mov**e if **P**arity **E**ven

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction         | Description                 |
| ------------------ | ------------------- | --------------------------- |
| `0F 4A /r`         | `CMOVPE r16, r/m16` | Move if parity even (PF=1). |
| `0F 4A /r`         | `CMOVPE r32, r/m32` | Move if parity even (PF=1). |
| `REX.W + 0F 4A /r` | `CMOVPE r64, r/m64` | Move if parity even (PF=1). |

For `cmp al, bl` with `al = 0x0a` and `bl = 0x05`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 1010    0x0a         10       10
bl              0000 0101    0x05          5        5
             ----------------------------------------
al - bl         0000 0101    0x05          5        5
true difference                            5        5

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    0    1
```

Here PF=1, so `cmovpe ecx, edx` copies `edx` into `ecx`: the stored difference, 0x05, has 2 bits
set, an even count.

## Related

- [`cmovp`](cmovp.md) -- the same opcode, `0F 4A`.
- [`cmovpo`](cmovpo.md) -- the opposite condition.
- [`jpe`](jpe.md) -- jumps on the same condition.
- [`setpe`](setpe.md) -- sets a byte on the same condition.
