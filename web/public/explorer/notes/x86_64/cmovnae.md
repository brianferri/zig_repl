# `cmovnae` -- **C**onditional **Mov**e if **N**ot **A**bove or **E**qual

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction          | Description                        |
| ------------------ | -------------------- | ---------------------------------- |
| `0F 42 /r`         | `CMOVNAE r16, r/m16` | Move if not above or equal (CF=1). |
| `0F 42 /r`         | `CMOVNAE r32, r/m32` | Move if not above or equal (CF=1). |
| `REX.W + 0F 42 /r` | `CMOVNAE r64, r/m64` | Move if not above or equal (CF=1). |

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the move happens when
`a < b` as unsigned numbers.

For `cmp al, bl` with `al = 0x20` and `bl = 0x21`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0010 0000    0x20         32       32
bl              0010 0001    0x21         33       33
             ----------------------------------------
al - bl         1111 1111    0xff        255       -1
true difference                           -1       -1

flag             CF   ZF   SF   OF   PF
after cmp         1    0    1    0    1
```

Here CF=1, so `cmovnae ecx, edx` copies `edx` into `ecx`: as unsigned bytes, 32 < 33, so the
subtraction borrows.

## Related

- [`cmovb`](cmovb.md), [`cmovc`](cmovc.md) -- the same opcode, `0F 42`.
- [`cmovae`](cmovae.md) -- the opposite condition.
- [`cmovnge`](cmovnge.md) -- the signed counterpart.
- [`jnae`](jnae.md) -- jumps on the same condition.
- [`setnae`](setnae.md) -- sets a byte on the same condition.
