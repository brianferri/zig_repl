# `cmovnp` -- **C**onditional **Mov**e if **N**ot **P**arity

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction         | Description                |
| ------------------ | ------------------- | -------------------------- |
| `0F 4B /r`         | `CMOVNP r16, r/m16` | Move if not parity (PF=0). |
| `0F 4B /r`         | `CMOVNP r32, r/m32` | Move if not parity (PF=0). |
| `REX.W + 0F 4B /r` | `CMOVNP r64, r/m64` | Move if not parity (PF=0). |

For `cmp al, bl` with `al = 0x08` and `bl = 0x01`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 1000    0x08          8        8
bl              0000 0001    0x01          1        1
             ----------------------------------------
al - bl         0000 0111    0x07          7        7
true difference                            7        7

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    0    0
```

Here PF=0, so `cmovnp ecx, edx` copies `edx` into `ecx`: the stored difference, 0x07, has 3 bits
set, an odd count.

## Related

- [`cmovpo`](cmovpo.md) -- the same opcode, `0F 4B`.
- [`cmovp`](cmovp.md) -- the opposite condition.
- [`jnp`](jnp.md) -- jumps on the same condition.
- [`setnp`](setnp.md) -- sets a byte on the same condition.
