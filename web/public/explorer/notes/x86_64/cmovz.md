# `cmovz` -- **C**onditional **Mov**e if **Z**ero

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction        | Description          |
| ------------------ | ------------------ | -------------------- |
| `0F 44 /r`         | `CMOVZ r16, r/m16` | Move if zero (ZF=1). |
| `0F 44 /r`         | `CMOVZ r32, r/m32` | Move if zero (ZF=1). |
| `REX.W + 0F 44 /r` | `CMOVZ r64, r/m64` | Move if zero (ZF=1). |

For `cmp al, bl` with `al = 0xff` and `bl = 0xff`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              1111 1111    0xff        255       -1
bl              1111 1111    0xff        255       -1
             ----------------------------------------
al - bl         0000 0000    0x00          0        0
true difference                            0        0

flag             CF   ZF   SF   OF   PF
after cmp         0    1    0    0    1
```

Here ZF=1, so `cmovz ecx, edx` copies `edx` into `ecx`: the two bytes are equal, so their difference
is 0.

## Related

- [`cmove`](cmove.md) -- the same opcode, `0F 44`.
- [`cmovnz`](cmovnz.md) -- the opposite condition.
- [`jz`](jz.md) -- jumps on the same condition.
- [`setz`](setz.md) -- sets a byte on the same condition.
