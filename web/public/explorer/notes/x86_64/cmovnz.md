# `cmovnz` -- **C**onditional **Mov**e if **N**ot **Z**ero

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction         | Description              |
| ------------------ | ------------------- | ------------------------ |
| `0F 45 /r`         | `CMOVNZ r16, r/m16` | Move if not zero (ZF=0). |
| `0F 45 /r`         | `CMOVNZ r32, r/m32` | Move if not zero (ZF=0). |
| `REX.W + 0F 45 /r` | `CMOVNZ r64, r/m64` | Move if not zero (ZF=0). |

For `cmp al, bl` with `al = 0xff` and `bl = 0x7f`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1111 1111    0xff        255       -1
bl              0111 1111    0x7f        127      127
             ----------------------------------------
al - bl         1000 0000    0x80        128     -128
true difference                          128     -128

flag             CF   ZF   SF   OF   PF
after cmp         0    0    1    0    0
```

Here ZF=0, so `cmovnz ecx, edx` copies `edx` into `ecx`: the two bytes differ, so their difference
isn't 0.

## Related

- [`cmovne`](cmovne.md) -- the same opcode, `0F 45`.
- [`cmovz`](cmovz.md) -- the opposite condition.
- [`jnz`](jnz.md) -- jumps on the same condition.
- [`setnz`](setnz.md) -- sets a byte on the same condition.
