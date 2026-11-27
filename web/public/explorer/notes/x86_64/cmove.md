# `cmove` -- **C**onditional **Mov**e if **E**qual

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction        | Description           |
| ------------------ | ------------------ | --------------------- |
| `0F 44 /r`         | `CMOVE r16, r/m16` | Move if equal (ZF=1). |
| `0F 44 /r`         | `CMOVE r32, r/m32` | Move if equal (ZF=1). |
| `REX.W + 0F 44 /r` | `CMOVE r64, r/m64` | Move if equal (ZF=1). |

After `cmp a, b`, the move happens when `a == b`.

For `cmp al, bl` with `al = 0x2a` and `bl = 0x2a`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0010 1010    0x2a         42       42
bl              0010 1010    0x2a         42       42
             ----------------------------------------
al - bl         0000 0000    0x00          0        0
true difference                            0        0

flag             CF   ZF   SF   OF   PF
after cmp         0    1    0    0    1
```

Here ZF=1, so `cmove ecx, edx` copies `edx` into `ecx`: the two bytes are equal, so their difference
is 0.

## Related

- [`cmovz`](cmovz.md) -- the same opcode, `0F 44`.
- [`cmovne`](cmovne.md) -- the opposite condition.
- [`je`](je.md) -- jumps on the same condition.
- [`sete`](sete.md) -- sets a byte on the same condition.
