# `cmovne` -- **C**onditional **Mov**e if **N**ot **E**qual

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction         | Description               |
| ------------------ | ------------------- | ------------------------- |
| `0F 45 /r`         | `CMOVNE r16, r/m16` | Move if not equal (ZF=0). |
| `0F 45 /r`         | `CMOVNE r32, r/m32` | Move if not equal (ZF=0). |
| `REX.W + 0F 45 /r` | `CMOVNE r64, r/m64` | Move if not equal (ZF=0). |

After `cmp a, b`, the move happens when `a != b`.

For `cmp al, bl` with `al = 0x2a` and `bl = 0x2b`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0010 1010    0x2a         42       42
bl              0010 1011    0x2b         43       43
             ----------------------------------------
al - bl         1111 1111    0xff        255       -1
true difference                           -1       -1

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    0    1
```

Here ZF=0, so `cmovne ecx, edx` copies `edx` into `ecx`: the two bytes differ, so their difference
isn't 0.

## Related

- [`cmovnz`](cmovnz.md) -- the same opcode, `0F 45`.
- [`cmove`](cmove.md) -- the opposite condition.
- [`jne`](jne.md) -- jumps on the same condition.
- [`setne`](setne.md) -- sets a byte on the same condition.
