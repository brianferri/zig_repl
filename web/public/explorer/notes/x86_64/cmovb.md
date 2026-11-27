# `cmovb` -- **C**onditional **Mov**e if **B**elow

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction        | Description           |
| ------------------ | ------------------ | --------------------- |
| `0F 42 /r`         | `CMOVB r16, r/m16` | Move if below (CF=1). |
| `0F 42 /r`         | `CMOVB r32, r/m32` | Move if below (CF=1). |
| `REX.W + 0F 42 /r` | `CMOVB r64, r/m64` | Move if below (CF=1). |

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the move happens when
`a < b` as unsigned numbers.

For `cmp al, bl` with `al = 0x03` and `bl = 0x05`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0011    0x03          3        3
bl              0000 0101    0x05          5        5
             ----------------------------------------
al - bl         1111 1110    0xfe        254       -2
true difference                           -2       -2

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    0    0
```

Here CF=1, so `cmovb ecx, edx` copies `edx` into `ecx`: as unsigned bytes, 3 < 5, so the subtraction
borrows.

## Related

- [`cmovc`](cmovc.md), [`cmovnae`](cmovnae.md) -- the same opcode, `0F 42`.
- [`cmovae`](cmovae.md) -- the opposite condition.
- [`cmovl`](cmovl.md) -- the signed counterpart.
- [`jb`](jb.md) -- jumps on the same condition.
- [`setb`](setb.md) -- sets a byte on the same condition.
