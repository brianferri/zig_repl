# `cmovnc` -- **C**onditional **Mov**e if **N**ot **C**arry

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction         | Description               |
| ------------------ | ------------------- | ------------------------- |
| `0F 43 /r`         | `CMOVNC r16, r/m16` | Move if not carry (CF=0). |
| `0F 43 /r`         | `CMOVNC r32, r/m32` | Move if not carry (CF=0). |
| `REX.W + 0F 43 /r` | `CMOVNC r64, r/m64` | Move if not carry (CF=0). |

For `cmp al, bl` with `al = 0x30` and `bl = 0x30`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0011 0000    0x30         48       48
bl              0011 0000    0x30         48       48
             ----------------------------------------
al - bl         0000 0000    0x00          0        0
true difference                            0        0

flag             CF   ZF   SF   OF   PF
after cmp         0    1    0    0    1
```

Here CF=0, so `cmovnc ecx, edx` copies `edx` into `ecx`: as unsigned bytes, 48 >= 48, so the
subtraction doesn't borrow.

## Related

- [`cmovae`](cmovae.md), [`cmovnb`](cmovnb.md) -- the same opcode, `0F 43`.
- [`cmovc`](cmovc.md) -- the opposite condition.
- [`jnc`](jnc.md) -- jumps on the same condition.
- [`setnc`](setnc.md) -- sets a byte on the same condition.
