# `cmovae` -- **C**onditional **Mov**e if **A**bove or **E**qual

[CMOVcc -- Conditional Move](sdm/cmovcc.md)

## Opcodes

| Opcode             | Instruction         | Description                    |
| ------------------ | ------------------- | ------------------------------ |
| `0F 43 /r`         | `CMOVAE r16, r/m16` | Move if above or equal (CF=0). |
| `0F 43 /r`         | `CMOVAE r32, r/m32` | Move if above or equal (CF=0). |
| `REX.W + 0F 43 /r` | `CMOVAE r64, r/m64` | Move if above or equal (CF=0). |

The SDM uses "above" and "below" for unsigned integers: after `cmp a, b`, the move happens when
`a >= b` as unsigned numbers.

For `cmp al, bl` with `al = 0x05` and `bl = 0x03`, the difference and the flags it leaves:

```
                   binary     hex   unsigned   signed
al              0000 0101    0x05          5        5
bl              0000 0011    0x03          3        3
             ----------------------------------------
al - bl         0000 0010    0x02          2        2
true difference                            2        2

flag             CF   ZF   SF   OF   PF
after cmp         0    0    0    0    0
```

Here CF=0, so `cmovae ecx, edx` copies `edx` into `ecx`: as unsigned bytes, 5 >= 3, so the
subtraction doesn't borrow.

## Related

- [`cmovnb`](cmovnb.md), [`cmovnc`](cmovnc.md) -- the same opcode, `0F 43`.
- [`cmovb`](cmovb.md) -- the opposite condition.
- [`cmovge`](cmovge.md) -- the signed counterpart.
- [`jae`](jae.md) -- jumps on the same condition.
- [`setae`](setae.md) -- sets a byte on the same condition.
