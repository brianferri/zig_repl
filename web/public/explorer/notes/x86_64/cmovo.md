# `cmovo` -- **C**onditional **Mov**e if **O**verflow

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction        | Description              |
| ------------------ | ------------------ | ------------------------ |
| `0F 40 /r`         | `CMOVO r16, r/m16` | Move if overflow (OF=1). |
| `0F 40 /r`         | `CMOVO r32, r/m32` | Move if overflow (OF=1). |
| `REX.W + 0F 40 /r` | `CMOVO r64, r/m64` | Move if overflow (OF=1). |

For `cmp al, bl` with `al = 0x80` and `bl = 0x01`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1000 0000    0x80        128     -128
bl              0000 0001    0x01          1        1
             ----------------------------------------
al - bl         0111 1111    0x7f        127      127
true difference                          127     -129

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    1    0
```

Here OF=1, so `cmovo ecx, edx` copies `edx` into `ecx`: the true signed difference, -129, doesn't
fit in a signed byte.

## Related

- [`cmovno`](cmovno.md) -- the opposite condition.
- [`jo`](jo.md) -- jumps on the same condition.
- [`seto`](seto.md) -- sets a byte on the same condition.
