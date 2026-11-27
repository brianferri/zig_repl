# `cmovc` -- **C**onditional **Mov**e if **C**arry

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction        | Description           |
| ------------------ | ------------------ | --------------------- |
| `0F 42 /r`         | `CMOVC r16, r/m16` | Move if carry (CF=1). |
| `0F 42 /r`         | `CMOVC r32, r/m32` | Move if carry (CF=1). |
| `REX.W + 0F 42 /r` | `CMOVC r64, r/m64` | Move if carry (CF=1). |

For `cmp al, bl` with `al = 0x00` and `bl = 0x01`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0000    0x00          0        0
bl              0000 0001    0x01          1        1
             ----------------------------------------
al - bl         1111 1111    0xff        255       -1
true difference                           -1       -1

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    0    1
```

Here CF=1, so `cmovc ecx, edx` copies `edx` into `ecx`: as unsigned bytes, 0 < 1, so the subtraction
borrows.

## Related

- [`cmovb`](cmovb.md), [`cmovnae`](cmovnae.md) -- the same opcode, `0F 42`.
- [`cmovnc`](cmovnc.md) -- the opposite condition.
- [`jc`](jc.md) -- jumps on the same condition.
- [`setc`](setc.md) -- sets a byte on the same condition.
