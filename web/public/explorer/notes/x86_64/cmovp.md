# `cmovp` -- **C**onditional **Mov**e if **P**arity

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction        | Description            |
| ------------------ | ------------------ | ---------------------- |
| `0F 4A /r`         | `CMOVP r16, r/m16` | Move if parity (PF=1). |
| `0F 4A /r`         | `CMOVP r32, r/m32` | Move if parity (PF=1). |
| `REX.W + 0F 4A /r` | `CMOVP r64, r/m64` | Move if parity (PF=1). |

For `cmp al, bl` with `al = 0x0f` and `bl = 0x0c`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 1111    0x0f         15       15
bl              0000 1100    0x0c         12       12
             ----------------------------------------
al - bl         0000 0011    0x03          3        3
true difference                            3        3

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    0    1
```

Here PF=1, so `cmovp ecx, edx` copies `edx` into `ecx`: the stored difference, 0x03, has 2 bits set,
an even count.

## Related

- [`cmovpe`](cmovpe.md) -- the same opcode, `0F 4A`.
- [`cmovnp`](cmovnp.md) -- the opposite condition.
- [`jp`](jp.md) -- jumps on the same condition.
- [`setp`](setp.md) -- sets a byte on the same condition.
